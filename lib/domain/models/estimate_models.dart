enum EstimateModule {
  construction('Construction'),
  interior('Interior'),
  exterior('Exterior');

  const EstimateModule(this.label);

  final String label;
}

enum TradeCategory {
  // Construction
  residential('Residential Construction', 'sq ft', 1850, EstimateModule.construction),
  commercial('Commercial Building', 'sq ft', 2450, EstimateModule.construction),
  industrial('Industrial Shed / Warehouse', 'sq ft', 1450, EstimateModule.construction),
  civil('Civil & Concrete', 'cu ft', 260, EstimateModule.construction),
  steel('Steel / TMT Reinforcement', 'kg', 76, EstimateModule.construction),
  brickwork('Brickwork / Masonry', 'cu ft', 185, EstimateModule.construction),
  plastering('Wall Plastering', 'sq ft', 48, EstimateModule.construction),
  labour('Labour Contracting', 'sq ft', 320, EstimateModule.construction),
  electrical('Electrical Contracting', 'point', 1150, EstimateModule.construction),
  plumbing('Plumbing & Sanitary', 'point', 1650, EstimateModule.construction),
  roofing('Roofing & Slab', 'sq ft', 320, EstimateModule.construction),
  waterproofing('Waterproofing Treatment', 'sq ft', 95, EstimateModule.construction),

  // Interior
  interior('Interior Fit-Out', 'sq ft', 1450, EstimateModule.interior),
  livingRoom('Living Room Interior', 'sq ft', 1250, EstimateModule.interior),
  bedroom('Bedroom Interior', 'sq ft', 1150, EstimateModule.interior),
  modularKitchen('Modular Kitchen', 'sq ft', 2200, EstimateModule.interior),
  bathroom('Bathroom Renovation', 'sq ft', 1800, EstimateModule.interior),
  falseCeiling('False Ceiling (Gypsum)', 'sq ft', 110, EstimateModule.interior),
  flooring('Flooring & Tiling', 'sq ft', 165, EstimateModule.interior),
  painting('Painting & Finishing', 'sq ft', 42, EstimateModule.interior),
  wardrobes('Wardrobes & Storage', 'sq ft', 1650, EstimateModule.interior),
  furniture('Custom Furniture', 'sq ft', 1550, EstimateModule.interior),
  interiorLighting('Interior Lighting Fixtures', 'point', 950, EstimateModule.interior),

  // Exterior
  elevation('Front Elevation Cladding', 'sq ft', 420, EstimateModule.exterior),
  exteriorPainting('Exterior Weather Paint', 'sq ft', 55, EstimateModule.exterior),
  landscaping('Landscaping & Lawn', 'sq ft', 140, EstimateModule.exterior),
  compoundWall('Compound Wall', 'rft', 1850, EstimateModule.exterior),
  gatesParking('Gate & Parking Shed', 'sq ft', 480, EstimateModule.exterior),
  paving('Paver Blocks / Paving', 'sq ft', 135, EstimateModule.exterior),
  outdoorLighting('Outdoor Lighting', 'point', 1450, EstimateModule.exterior);

  const TradeCategory(
    this.label,
    this.defaultUnit,
    this.defaultRateInr,
    this.module,
  );

  final String label;
  final String defaultUnit;
  final double defaultRateInr;
  final EstimateModule module;

  static List<TradeCategory> filter({
    EstimateModule? module,
    String query = '',
  }) {
    final normalized = query.trim().toLowerCase();
    return TradeCategory.values.where((trade) {
      if (module != null && trade.module != module) return false;
      if (normalized.isEmpty) return true;
      return trade.label.toLowerCase().contains(normalized) ||
          trade.module.label.toLowerCase().contains(normalized) ||
          trade.defaultUnit.toLowerCase().contains(normalized);
    }).toList();
  }
}

class EstimateLineItem {
  const EstimateLineItem({
    required this.id,
    required this.title,
    required this.trade,
    required this.quantity,
    required this.unit,
    required this.unitRate,
    required this.wastagePercent,
  });

  final String id;
  final String title;
  final TradeCategory trade;
  final double quantity;
  final String unit;
  final double unitRate;
  final double wastagePercent;

  double get baseAmount => quantity * unitRate;
  double get wastageAmount => baseAmount * (wastagePercent / 100);
  double get subtotal => baseAmount + wastageAmount;

  EstimateLineItem copyWith({
    String? title,
    TradeCategory? trade,
    double? quantity,
    String? unit,
    double? unitRate,
    double? wastagePercent,
  }) {
    return EstimateLineItem(
      id: id,
      title: title ?? this.title,
      trade: trade ?? this.trade,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      unitRate: unitRate ?? this.unitRate,
      wastagePercent: wastagePercent ?? this.wastagePercent,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'trade': trade.name,
        'quantity': quantity,
        'unit': unit,
        'unitRate': unitRate,
        'wastagePercent': wastagePercent,
      };

  factory EstimateLineItem.fromJson(Map<String, dynamic> json) {
    final tradeName = json['trade'] as String?;
    final trade = TradeCategory.values.firstWhere(
      (t) => t.name == tradeName,
      orElse: () => TradeCategory.residential,
    );
    return EstimateLineItem(
      id: (json['id'] as String?) ?? '${DateTime.now().microsecondsSinceEpoch}',
      title: (json['title'] as String?) ?? trade.label,
      trade: trade,
      quantity: ((json['quantity'] as num?) ?? 0).toDouble(),
      unit: (json['unit'] as String?) ?? trade.defaultUnit,
      unitRate: ((json['unitRate'] as num?) ?? 0).toDouble(),
      wastagePercent: ((json['wastagePercent'] as num?) ?? 0).toDouble(),
    );
  }
}

class EstimateSummary {
  const EstimateSummary({
    required this.baseTotal,
    required this.wastageTotal,
    required this.subtotal,
    required this.contingencyAmount,
    required this.taxableTotal,
    required this.gstAmount,
    required this.grandTotal,
  });

  final double baseTotal;
  final double wastageTotal;
  final double subtotal;
  final double contingencyAmount;
  final double taxableTotal;
  final double gstAmount;
  final double grandTotal;
}

EstimateSummary computeEstimateSummary({
  required List<EstimateLineItem> items,
  double contingencyPercent = 5,
  double gstPercent = 18,
}) {
  final safeContingency = contingencyPercent < 0 ? 0.0 : contingencyPercent;
  final safeGst = gstPercent < 0 ? 0.0 : gstPercent;

  final baseTotal = items.fold<double>(0, (s, i) => s + i.baseAmount);
  final wastageTotal = items.fold<double>(0, (s, i) => s + i.wastageAmount);
  final subtotal = baseTotal + wastageTotal;
  final contingencyAmount = subtotal * (safeContingency / 100);
  final taxableTotal = subtotal + contingencyAmount;
  final gstAmount = taxableTotal * (safeGst / 100);
  final grandTotal = taxableTotal + gstAmount;

  return EstimateSummary(
    baseTotal: baseTotal,
    wastageTotal: wastageTotal,
    subtotal: subtotal,
    contingencyAmount: contingencyAmount,
    taxableTotal: taxableTotal,
    gstAmount: gstAmount,
    grandTotal: grandTotal,
  );
}

class SavedEstimateProject {
  const SavedEstimateProject({
    required this.id,
    required this.projectName,
    required this.clientName,
    required this.currency,
    required this.contingencyPercent,
    required this.gstPercent,
    required this.items,
    required this.savedAtIso,
  });

  final String id;
  final String projectName;
  final String clientName;
  final String currency;
  final double contingencyPercent;
  final double gstPercent;
  final List<EstimateLineItem> items;
  final String savedAtIso;

  EstimateSummary get summary => computeEstimateSummary(
        items: items,
        contingencyPercent: contingencyPercent,
        gstPercent: gstPercent,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'projectName': projectName,
        'clientName': clientName,
        'currency': currency,
        'contingencyPercent': contingencyPercent,
        'gstPercent': gstPercent,
        'savedAtIso': savedAtIso,
        'items': items.map((e) => e.toJson()).toList(),
      };

  factory SavedEstimateProject.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List<dynamic>?) ?? const [];
    return SavedEstimateProject(
      id: (json['id'] as String?) ?? '${DateTime.now().microsecondsSinceEpoch}',
      projectName: (json['projectName'] as String?) ?? 'Untitled Project',
      clientName: (json['clientName'] as String?) ?? 'Client',
      currency: (json['currency'] as String?) ?? '₹',
      contingencyPercent: ((json['contingencyPercent'] as num?) ?? 5).toDouble(),
      gstPercent: ((json['gstPercent'] as num?) ?? 18).toDouble(),
      savedAtIso: (json['savedAtIso'] as String?) ?? DateTime.now().toIso8601String(),
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(EstimateLineItem.fromJson)
          .toList(),
    );
  }
}

class RoomPrepQuantities {
  const RoomPrepQuantities({
    required this.floorAreaSqFt,
    required this.ceilingAreaSqFt,
    required this.perimeterRft,
    required this.grossWallAreaSqFt,
    required this.netWallAreaSqFt,
    required this.estimatedPaintLitresTwoCoats,
  });

  final double floorAreaSqFt;
  final double ceilingAreaSqFt;
  final double perimeterRft;
  final double grossWallAreaSqFt;
  final double netWallAreaSqFt;
  final double estimatedPaintLitresTwoCoats;
}

RoomPrepQuantities computeRoomPrepQuantities({
  required double lengthFt,
  required double widthFt,
  required double heightFt,
  double openingsDeductionPercent = 15,
}) {
  final l = lengthFt < 0 ? 0.0 : lengthFt;
  final w = widthFt < 0 ? 0.0 : widthFt;
  final h = heightFt < 0 ? 0.0 : heightFt;
  final deduction = openingsDeductionPercent.clamp(0.0, 60.0);

  final floorArea = l * w;
  final perimeter = 2 * (l + w);
  final grossWall = perimeter * h;
  final netWall = grossWall * (1 - deduction / 100);
  // Typical interior emulsion coverage: ~120 sq ft per litre for 2 coats combined.
  final paintLitres = (netWall + floorArea) / 120;

  return RoomPrepQuantities(
    floorAreaSqFt: floorArea,
    ceilingAreaSqFt: floorArea,
    perimeterRft: perimeter,
    grossWallAreaSqFt: grossWall,
    netWallAreaSqFt: netWall,
    estimatedPaintLitresTwoCoats: paintLitres,
  );
}

String formatEstimateShareText({
  required String projectName,
  required String clientName,
  required String currency,
  required List<EstimateLineItem> items,
  required EstimateSummary summary,
  required double contingencyPercent,
  required double gstPercent,
}) {
  final buf = StringBuffer()
    ..writeln('ESTIMATE AI — Cost Estimate & BOQ')
    ..writeln('Project: $projectName')
    ..writeln('Client: $clientName')
    ..writeln('Items (${items.length}):');
  for (final item in items) {
    buf.writeln(
      '• ${item.title} (${item.trade.module.label} · ${item.quantity.toStringAsFixed(1)} ${item.unit} × $currency${item.unitRate.toStringAsFixed(2)}, +${item.wastagePercent.toStringAsFixed(1)}% waste) = $currency${item.subtotal.toStringAsFixed(2)}',
    );
  }
  buf
    ..writeln('---')
    ..writeln('Base Total: $currency${summary.baseTotal.toStringAsFixed(2)}')
    ..writeln('Wastage: $currency${summary.wastageTotal.toStringAsFixed(2)}')
    ..writeln(
      'Contingency (${contingencyPercent.toStringAsFixed(1)}%): $currency${summary.contingencyAmount.toStringAsFixed(2)}',
    )
    ..writeln(
      'GST / Tax (${gstPercent.toStringAsFixed(1)}%): $currency${summary.gstAmount.toStringAsFixed(2)}',
    )
    ..writeln('Grand Total: $currency${summary.grandTotal.toStringAsFixed(2)}')
    ..writeln(
      'Note: Preliminary estimate only. Final costs require site measurement and contractor quotes.',
    );
  return buf.toString();
}

class UpdateCheckResult {
  const UpdateCheckResult({
    required this.updateAvailable,
    required this.safeToInstall,
    required this.certificateMatch,
    this.latestVersionName,
    this.latestVersionCode,
    this.sha256,
    this.downloadUrl,
    this.mirrorDownloadUrl,
    this.message,
  });

  final bool updateAvailable;
  final bool safeToInstall;
  final bool? certificateMatch;
  final String? latestVersionName;
  final int? latestVersionCode;
  final String? sha256;
  final String? downloadUrl;
  final String? mirrorDownloadUrl;
  final String? message;

  bool get hasHttpsDownloadUrl =>
      downloadUrl != null && downloadUrl!.startsWith('https://');

  factory UpdateCheckResult.fromJson(Map<String, dynamic> json) {
    final rawUrl = json['downloadUrl'] as String?;
    final httpsUrl =
        rawUrl != null && rawUrl.startsWith('https://') ? rawUrl : null;
    final rawMirror = json['mirrorDownloadUrl'] as String?;
    final httpsMirror =
        rawMirror != null && rawMirror.startsWith('https://') ? rawMirror : null;
    final rawSafe = (json['safeToInstall'] as bool?) ?? false;
    return UpdateCheckResult(
      updateAvailable: (json['updateAvailable'] as bool?) ?? false,
      safeToInstall: rawSafe && (rawUrl == null || httpsUrl != null),
      certificateMatch: json['certificateMatch'] as bool?,
      latestVersionName: json['latestVersionName'] as String?,
      latestVersionCode: (json['latestVersionCode'] as num?)?.toInt(),
      sha256: json['sha256'] as String?,
      downloadUrl: httpsUrl,
      mirrorDownloadUrl: httpsMirror,
      message: json['message'] as String?,
    );
  }
}
