enum TradeCategory {
  residential('Residential Construction', 'sq ft', 1850),
  civil('Civil & Concrete', 'cu ft', 260),
  electrical('Electrical Contracting', 'point', 1150),
  plumbing('Plumbing & Sanitary', 'point', 1650),
  painting('Painting & Finishing', 'sq ft', 42),
  interior('Interior Fit-Out', 'sq ft', 1450);

  const TradeCategory(this.label, this.defaultUnit, this.defaultRateInr);

  final String label;
  final String defaultUnit;
  final double defaultRateInr;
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

class UpdateCheckResult {
  const UpdateCheckResult({
    required this.updateAvailable,
    required this.safeToInstall,
    required this.certificateMatch,
    this.latestVersionName,
    this.latestVersionCode,
    this.sha256,
    this.downloadUrl,
    this.message,
  });

  final bool updateAvailable;
  final bool safeToInstall;
  final bool? certificateMatch;
  final String? latestVersionName;
  final int? latestVersionCode;
  final String? sha256;
  final String? downloadUrl;
  final String? message;

  factory UpdateCheckResult.fromJson(Map<String, dynamic> json) {
    return UpdateCheckResult(
      updateAvailable: (json['updateAvailable'] as bool?) ?? false,
      safeToInstall: (json['safeToInstall'] as bool?) ?? false,
      certificateMatch: json['certificateMatch'] as bool?,
      latestVersionName: json['latestVersionName'] as String?,
      latestVersionCode: (json['latestVersionCode'] as num?)?.toInt(),
      sha256: json['sha256'] as String?,
      downloadUrl: json['downloadUrl'] as String?,
      message: json['message'] as String?,
    );
  }
}
