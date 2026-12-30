import 'estimate_models.dart';

enum ProjectClassification {
  residential('Residential'),
  commercial('Commercial'),
  industrial('Industrial'),
  institutional('Institutional'),
  government('Government'),
  infrastructure('Infrastructure'),
  agricultural('Agricultural'),
  renovation('Renovation'),
  interior('Interior'),
  exterior('Exterior'),
  mixedUse('Mixed-Use');

  const ProjectClassification(this.label);
  final String label;
}

enum ProjectStatus {
  planning('Planning', 0.12),
  design('Design', 0.25),
  estimation('Estimation', 0.40),
  approved('Approved', 0.55),
  inProgress('In Progress', 0.72),
  onHold('On Hold', 0.50),
  completed('Completed', 1.0),
  cancelled('Cancelled', 0.0);

  const ProjectStatus(this.label, this.defaultProgress);
  final String label;
  final double defaultProgress;
}

class ProjectDocumentRef {
  const ProjectDocumentRef({
    required this.id,
    required this.name,
    required this.docType,
    required this.addedDateIso,
    this.notes = '',
  });

  final String id;
  final String name;
  final String docType;
  final String addedDateIso;
  final String notes;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'docType': docType,
        'addedDateIso': addedDateIso,
        'notes': notes,
      };

  factory ProjectDocumentRef.fromJson(Map<String, dynamic> json) =>
      ProjectDocumentRef(
        id: (json['id'] as String?) ?? '${DateTime.now().microsecondsSinceEpoch}',
        name: (json['name'] as String?) ?? 'Document',
        docType: (json['docType'] as String?) ?? 'PDF',
        addedDateIso: (json['addedDateIso'] as String?) ?? '',
        notes: (json['notes'] as String?) ?? '',
      );
}

class LabourRecord {
  const LabourRecord({
    required this.id,
    required this.role,
    required this.workers,
    required this.days,
    required this.dailyRate,
    this.projectId,
    this.remarks = '',
  });

  final String id;
  final String role;
  final double workers;
  final double days;
  final double dailyRate;
  final String? projectId;
  final String remarks;

  double get totalCost => workers * days * dailyRate;

  Map<String, dynamic> toJson() => {
        'id': id,
        'role': role,
        'workers': workers,
        'days': days,
        'dailyRate': dailyRate,
        'projectId': projectId,
        'remarks': remarks,
      };

  factory LabourRecord.fromJson(Map<String, dynamic> json) => LabourRecord(
        id: (json['id'] as String?) ?? '${DateTime.now().microsecondsSinceEpoch}',
        role: (json['role'] as String?) ?? 'Mason',
        workers: ((json['workers'] as num?) ?? 1).toDouble(),
        days: ((json['days'] as num?) ?? 1).toDouble(),
        dailyRate: ((json['dailyRate'] as num?) ?? 750).toDouble(),
        projectId: json['projectId'] as String?,
        remarks: (json['remarks'] as String?) ?? '',
      );
}

class ProjectRecord {
  const ProjectRecord({
    required this.id,
    required this.projectName,
    required this.classification,
    required this.status,
    required this.clientName,
    this.clientPhone = '',
    this.clientEmail = '',
    this.siteAddress = '',
    this.city = '',
    this.state = '',
    this.pinCode = '',
    this.description = '',
    required this.createdDateIso,
    this.expectedCompletionIso = '',
    // Specs
    this.plotAreaSqFt = 0,
    this.builtUpAreaSqFt = 0,
    this.carpetAreaSqFt = 0,
    this.plinthAreaSqFt = 0,
    this.floors = 1,
    this.buildingHeightFt = 10,
    this.rooms = 0,
    this.bathrooms = 0,
    this.structuralSystem = 'RCC Framed',
    this.foundationType = 'Isolated Footing',
    this.roofType = 'Conventional RCC Slab',
    this.wallType = 'AAC Blocks',
    this.flooringType = 'Vitrified Tiles',
    // Financials
    this.estimatedBudget = 0,
    this.materialBudget = 0,
    this.labourBudget = 0,
    this.equipmentBudget = 0,
    this.transportBudget = 0,
    this.contingencyPercent = 5,
    this.gstPercent = 18,
    this.actualExpenditure = 0,
    this.progressPercent = 0.15,
    this.archived = false,
    this.currency = '₹',
    this.boqItems = const [],
    this.labourRecords = const [],
    this.documents = const [],
  });

  final String id;
  final String projectName;
  final ProjectClassification classification;
  final ProjectStatus status;
  final String clientName;
  final String clientPhone;
  final String clientEmail;
  final String siteAddress;
  final String city;
  final String state;
  final String pinCode;
  final String description;
  final String createdDateIso;
  final String expectedCompletionIso;

  final double plotAreaSqFt;
  final double builtUpAreaSqFt;
  final double carpetAreaSqFt;
  final double plinthAreaSqFt;
  final int floors;
  final double buildingHeightFt;
  final int rooms;
  final int bathrooms;
  final String structuralSystem;
  final String foundationType;
  final String roofType;
  final String wallType;
  final String flooringType;

  final double estimatedBudget;
  final double materialBudget;
  final double labourBudget;
  final double equipmentBudget;
  final double transportBudget;
  final double contingencyPercent;
  final double gstPercent;
  final double actualExpenditure;
  final double progressPercent;
  final bool archived;
  final String currency;
  final List<EstimateLineItem> boqItems;
  final List<LabourRecord> labourRecords;
  final List<ProjectDocumentRef> documents;

  EstimateSummary get boqSummary => computeEstimateSummary(
        items: boqItems,
        contingencyPercent: contingencyPercent,
        gstPercent: gstPercent,
      );

  double get labourTotal =>
      labourRecords.fold<double>(0, (s, l) => s + l.totalCost);

  double get estimatedProjectCost {
    if (boqItems.isNotEmpty || labourRecords.isNotEmpty) {
      return boqSummary.grandTotal + labourTotal;
    }
    final base = materialBudget + labourBudget + equipmentBudget + transportBudget;
    return base > 0 ? base * (1 + contingencyPercent / 100) : estimatedBudget;
  }

  double get remainingBudget =>
      (estimatedBudget > 0 ? estimatedBudget : estimatedProjectCost) -
      actualExpenditure;

  double get costVariation {
    final target = estimatedBudget > 0 ? estimatedBudget : estimatedProjectCost;
    if (target <= 0) return 0;
    return actualExpenditure - target;
  }

  ProjectRecord copyWith({
    String? id,
    String? projectName,
    ProjectClassification? classification,
    ProjectStatus? status,
    String? clientName,
    String? clientPhone,
    String? clientEmail,
    String? siteAddress,
    String? city,
    String? state,
    String? pinCode,
    String? description,
    String? expectedCompletionIso,
    double? plotAreaSqFt,
    double? builtUpAreaSqFt,
    double? carpetAreaSqFt,
    double? plinthAreaSqFt,
    int? floors,
    double? buildingHeightFt,
    int? rooms,
    int? bathrooms,
    String? structuralSystem,
    String? foundationType,
    String? roofType,
    String? wallType,
    String? flooringType,
    double? estimatedBudget,
    double? materialBudget,
    double? labourBudget,
    double? equipmentBudget,
    double? transportBudget,
    double? contingencyPercent,
    double? gstPercent,
    double? actualExpenditure,
    double? progressPercent,
    bool? archived,
    String? currency,
    List<EstimateLineItem>? boqItems,
    List<LabourRecord>? labourRecords,
    List<ProjectDocumentRef>? documents,
  }) {
    return ProjectRecord(
      id: id ?? this.id,
      projectName: projectName ?? this.projectName,
      classification: classification ?? this.classification,
      status: status ?? this.status,
      clientName: clientName ?? this.clientName,
      clientPhone: clientPhone ?? this.clientPhone,
      clientEmail: clientEmail ?? this.clientEmail,
      siteAddress: siteAddress ?? this.siteAddress,
      city: city ?? this.city,
      state: state ?? this.state,
      pinCode: pinCode ?? this.pinCode,
      description: description ?? this.description,
      createdDateIso: createdDateIso,
      expectedCompletionIso: expectedCompletionIso ?? this.expectedCompletionIso,
      plotAreaSqFt: plotAreaSqFt ?? this.plotAreaSqFt,
      builtUpAreaSqFt: builtUpAreaSqFt ?? this.builtUpAreaSqFt,
      carpetAreaSqFt: carpetAreaSqFt ?? this.carpetAreaSqFt,
      plinthAreaSqFt: plinthAreaSqFt ?? this.plinthAreaSqFt,
      floors: floors ?? this.floors,
      buildingHeightFt: buildingHeightFt ?? this.buildingHeightFt,
      rooms: rooms ?? this.rooms,
      bathrooms: bathrooms ?? this.bathrooms,
      structuralSystem: structuralSystem ?? this.structuralSystem,
      foundationType: foundationType ?? this.foundationType,
      roofType: roofType ?? this.roofType,
      wallType: wallType ?? this.wallType,
      flooringType: flooringType ?? this.flooringType,
      estimatedBudget: estimatedBudget ?? this.estimatedBudget,
      materialBudget: materialBudget ?? this.materialBudget,
      labourBudget: labourBudget ?? this.labourBudget,
      equipmentBudget: equipmentBudget ?? this.equipmentBudget,
      transportBudget: transportBudget ?? this.transportBudget,
      contingencyPercent: contingencyPercent ?? this.contingencyPercent,
      gstPercent: gstPercent ?? this.gstPercent,
      actualExpenditure: actualExpenditure ?? this.actualExpenditure,
      progressPercent: progressPercent ?? this.progressPercent,
      archived: archived ?? this.archived,
      currency: currency ?? this.currency,
      boqItems: boqItems ?? this.boqItems,
      labourRecords: labourRecords ?? this.labourRecords,
      documents: documents ?? this.documents,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'projectName': projectName,
        'classification': classification.name,
        'status': status.name,
        'clientName': clientName,
        'clientPhone': clientPhone,
        'clientEmail': clientEmail,
        'siteAddress': siteAddress,
        'city': city,
        'state': state,
        'pinCode': pinCode,
        'description': description,
        'createdDateIso': createdDateIso,
        'expectedCompletionIso': expectedCompletionIso,
        'plotAreaSqFt': plotAreaSqFt,
        'builtUpAreaSqFt': builtUpAreaSqFt,
        'carpetAreaSqFt': carpetAreaSqFt,
        'plinthAreaSqFt': plinthAreaSqFt,
        'floors': floors,
        'buildingHeightFt': buildingHeightFt,
        'rooms': rooms,
        'bathrooms': bathrooms,
        'structuralSystem': structuralSystem,
        'foundationType': foundationType,
        'roofType': roofType,
        'wallType': wallType,
        'flooringType': flooringType,
        'estimatedBudget': estimatedBudget,
        'materialBudget': materialBudget,
        'labourBudget': labourBudget,
        'equipmentBudget': equipmentBudget,
        'transportBudget': transportBudget,
        'contingencyPercent': contingencyPercent,
        'gstPercent': gstPercent,
        'actualExpenditure': actualExpenditure,
        'progressPercent': progressPercent,
        'archived': archived,
        'currency': currency,
        'boqItems': boqItems.map((e) => e.toJson()).toList(),
        'labourRecords': labourRecords.map((e) => e.toJson()).toList(),
        'documents': documents.map((e) => e.toJson()).toList(),
      };

  factory ProjectRecord.fromJson(Map<String, dynamic> json) => ProjectRecord(
        id: (json['id'] as String?) ?? 'PRJ-1',
        projectName: (json['projectName'] as String?) ?? 'Untitled Project',
        classification: ProjectClassification.values.firstWhere(
          (c) => c.name == json['classification'],
          orElse: () => ProjectClassification.residential,
        ),
        status: ProjectStatus.values.firstWhere(
          (s) => s.name == json['status'],
          orElse: () => ProjectStatus.planning,
        ),
        clientName: (json['clientName'] as String?) ?? 'Client',
        clientPhone: (json['clientPhone'] as String?) ?? '',
        clientEmail: (json['clientEmail'] as String?) ?? '',
        siteAddress: (json['siteAddress'] as String?) ?? '',
        city: (json['city'] as String?) ?? '',
        state: (json['state'] as String?) ?? '',
        pinCode: (json['pinCode'] as String?) ?? '',
        description: (json['description'] as String?) ?? '',
        createdDateIso: (json['createdDateIso'] as String?) ??
            DateTime.now().toIso8601String().split('T').first,
        expectedCompletionIso: (json['expectedCompletionIso'] as String?) ?? '',
        plotAreaSqFt: ((json['plotAreaSqFt'] as num?) ?? 0).toDouble(),
        builtUpAreaSqFt: ((json['builtUpAreaSqFt'] as num?) ?? 0).toDouble(),
        carpetAreaSqFt: ((json['carpetAreaSqFt'] as num?) ?? 0).toDouble(),
        plinthAreaSqFt: ((json['plinthAreaSqFt'] as num?) ?? 0).toDouble(),
        floors: ((json['floors'] as num?) ?? 1).toInt(),
        buildingHeightFt: ((json['buildingHeightFt'] as num?) ?? 10).toDouble(),
        rooms: ((json['rooms'] as num?) ?? 0).toInt(),
        bathrooms: ((json['bathrooms'] as num?) ?? 0).toInt(),
        structuralSystem: (json['structuralSystem'] as String?) ?? 'RCC Framed',
        foundationType: (json['foundationType'] as String?) ?? 'Isolated Footing',
        roofType: (json['roofType'] as String?) ?? 'Conventional RCC Slab',
        wallType: (json['wallType'] as String?) ?? 'AAC Blocks',
        flooringType: (json['flooringType'] as String?) ?? 'Vitrified Tiles',
        estimatedBudget: ((json['estimatedBudget'] as num?) ?? 0).toDouble(),
        materialBudget: ((json['materialBudget'] as num?) ?? 0).toDouble(),
        labourBudget: ((json['labourBudget'] as num?) ?? 0).toDouble(),
        equipmentBudget: ((json['equipmentBudget'] as num?) ?? 0).toDouble(),
        transportBudget: ((json['transportBudget'] as num?) ?? 0).toDouble(),
        contingencyPercent: ((json['contingencyPercent'] as num?) ?? 5).toDouble(),
        gstPercent: ((json['gstPercent'] as num?) ?? 18).toDouble(),
        actualExpenditure: ((json['actualExpenditure'] as num?) ?? 0).toDouble(),
        progressPercent: ((json['progressPercent'] as num?) ?? 0.15).toDouble(),
        archived: (json['archived'] as bool?) ?? false,
        currency: (json['currency'] as String?) ?? '₹',
        boqItems: ((json['boqItems'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(EstimateLineItem.fromJson)
            .toList(),
        labourRecords: ((json['labourRecords'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(LabourRecord.fromJson)
            .toList(),
        documents: ((json['documents'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(ProjectDocumentRef.fromJson)
            .toList(),
      );
}

enum NoteCategory {
  siteInspection('Site Inspection'),
  materialRequirements('Material Requirements'),
  clientInstructions('Client Instructions'),
  structuralObservations('Structural Observations'),
  architecturalObservations('Architectural Observations'),
  labourInstructions('Labour Instructions'),
  contractorInstructions('Contractor Instructions'),
  safetyObservations('Safety Observations'),
  measurementNotes('Measurement Notes'),
  dailyProgress('Daily Progress'),
  paymentRecords('Payment Records'),
  generalNotes('General Notes');

  const NoteCategory(this.label);
  final String label;
}

class NoteChecklistItem {
  const NoteChecklistItem({required this.text, this.done = false});
  final String text;
  final bool done;

  NoteChecklistItem copyWith({bool? done}) =>
      NoteChecklistItem(text: text, done: done ?? this.done);

  Map<String, dynamic> toJson() => {'text': text, 'done': done};

  factory NoteChecklistItem.fromJson(Map<String, dynamic> json) =>
      NoteChecklistItem(
        text: (json['text'] as String?) ?? '',
        done: (json['done'] as bool?) ?? false,
      );
}

class ProjectNote {
  const ProjectNote({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.dateIso,
    this.pinned = false,
    this.projectId,
    this.attachmentLabel = '',
    this.checklist = const [],
  });

  final String id;
  final String title;
  final String body;
  final NoteCategory category;
  final String dateIso;
  final bool pinned;
  final String? projectId;
  final String attachmentLabel;
  final List<NoteChecklistItem> checklist;

  ProjectNote copyWith({
    String? title,
    String? body,
    NoteCategory? category,
    bool? pinned,
    String? projectId,
    String? attachmentLabel,
    List<NoteChecklistItem>? checklist,
  }) =>
      ProjectNote(
        id: id,
        title: title ?? this.title,
        body: body ?? this.body,
        category: category ?? this.category,
        dateIso: dateIso,
        pinned: pinned ?? this.pinned,
        projectId: projectId ?? this.projectId,
        attachmentLabel: attachmentLabel ?? this.attachmentLabel,
        checklist: checklist ?? this.checklist,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'category': category.name,
        'dateIso': dateIso,
        'pinned': pinned,
        'projectId': projectId,
        'attachmentLabel': attachmentLabel,
        'checklist': checklist.map((c) => c.toJson()).toList(),
      };

  factory ProjectNote.fromJson(Map<String, dynamic> json) => ProjectNote(
        id: (json['id'] as String?) ?? '${DateTime.now().microsecondsSinceEpoch}',
        title: (json['title'] as String?) ?? 'Note',
        body: (json['body'] as String?) ?? '',
        category: NoteCategory.values.firstWhere(
          (c) => c.name == json['category'],
          orElse: () => NoteCategory.generalNotes,
        ),
        dateIso: (json['dateIso'] as String?) ??
            DateTime.now().toIso8601String().split('T').first,
        pinned: (json['pinned'] as bool?) ?? false,
        projectId: json['projectId'] as String?,
        attachmentLabel: (json['attachmentLabel'] as String?) ?? '',
        checklist: ((json['checklist'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(NoteChecklistItem.fromJson)
            .toList(),
      );
}

class CustomerProfile {
  const CustomerProfile({
    this.fullName = '',
    this.companyName = '',
    this.role = 'Civil Engineer / Contractor',
    this.email = '',
    this.phone = '',
    this.city = '',
  });

  final String fullName;
  final String companyName;
  final String role;
  final String email;
  final String phone;
  final String city;

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'companyName': companyName,
        'role': role,
        'email': email,
        'phone': phone,
        'city': city,
      };

  factory CustomerProfile.fromJson(Map<String, dynamic> json) => CustomerProfile(
        fullName: (json['fullName'] as String?) ?? '',
        companyName: (json['companyName'] as String?) ?? '',
        role: (json['role'] as String?) ?? 'Civil Engineer / Contractor',
        email: (json['email'] as String?) ?? '',
        phone: (json['phone'] as String?) ?? '',
        city: (json['city'] as String?) ?? '',
      );
}

class AppSettings {
  const AppSettings({
    this.darkMode = true,
    this.themePresetName = 'luxuryGold',
    this.accentName = 'presetDefault',
    this.fontScaleName = 'normal',
    this.textAppearanceName = 'standard',
    this.themeModeSetting = 'dark',
    this.currency = '₹',
    this.includeDeveloperCreditInPdf = true,
    this.defaultGstPercent = 18,
    this.defaultContingencyPercent = 5,
    this.supportEmail = 'support@estimateai.app',
  });

  final bool darkMode;
  final String themePresetName;
  final String accentName;
  final String fontScaleName;
  final String textAppearanceName;
  /// 'light', 'dark', or 'system'
  final String themeModeSetting;
  final String currency;
  final bool includeDeveloperCreditInPdf;
  final double defaultGstPercent;
  final double defaultContingencyPercent;
  final String supportEmail;

  AppSettings copyWith({
    bool? darkMode,
    String? themePresetName,
    String? accentName,
    String? fontScaleName,
    String? textAppearanceName,
    String? themeModeSetting,
    String? currency,
    bool? includeDeveloperCreditInPdf,
    double? defaultGstPercent,
    double? defaultContingencyPercent,
    String? supportEmail,
  }) =>
      AppSettings(
        darkMode: darkMode ?? this.darkMode,
        themePresetName: themePresetName ?? this.themePresetName,
        accentName: accentName ?? this.accentName,
        fontScaleName: fontScaleName ?? this.fontScaleName,
        textAppearanceName: textAppearanceName ?? this.textAppearanceName,
        themeModeSetting: themeModeSetting ?? this.themeModeSetting,
        currency: currency ?? this.currency,
        includeDeveloperCreditInPdf:
            includeDeveloperCreditInPdf ?? this.includeDeveloperCreditInPdf,
        defaultGstPercent: defaultGstPercent ?? this.defaultGstPercent,
        defaultContingencyPercent:
            defaultContingencyPercent ?? this.defaultContingencyPercent,
        supportEmail: supportEmail ?? this.supportEmail,
      );

  Map<String, dynamic> toJson() => {
        'darkMode': darkMode,
        'themePresetName': themePresetName,
        'accentName': accentName,
        'fontScaleName': fontScaleName,
        'textAppearanceName': textAppearanceName,
        'themeModeSetting': themeModeSetting,
        'currency': currency,
        'includeDeveloperCreditInPdf': includeDeveloperCreditInPdf,
        'defaultGstPercent': defaultGstPercent,
        'defaultContingencyPercent': defaultContingencyPercent,
        'supportEmail': supportEmail,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final legacyDark = (json['darkMode'] as bool?) ?? true;
    return AppSettings(
      darkMode: legacyDark,
      themePresetName: (json['themePresetName'] as String?) ??
          (legacyDark ? 'luxuryGold' : 'premiumLight'),
      accentName: (json['accentName'] as String?) ?? 'presetDefault',
      fontScaleName: (json['fontScaleName'] as String?) ?? 'normal',
      textAppearanceName: (json['textAppearanceName'] as String?) ?? 'standard',
      themeModeSetting: (json['themeModeSetting'] as String?) ??
          (legacyDark ? 'dark' : 'light'),
      currency: (json['currency'] as String?) ?? '₹',
      includeDeveloperCreditInPdf:
          (json['includeDeveloperCreditInPdf'] as bool?) ?? true,
      defaultGstPercent: ((json['defaultGstPercent'] as num?) ?? 18).toDouble(),
      defaultContingencyPercent:
          ((json['defaultContingencyPercent'] as num?) ?? 5).toDouble(),
      supportEmail: (json['supportEmail'] as String?) ?? 'support@estimateai.app',
    );
  }
}

class AppNotificationItem {
  const AppNotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.timestampIso,
    this.read = false,
  });

  final String id;
  final String title;
  final String message;
  final String timestampIso;
  final bool read;

  AppNotificationItem copyWith({bool? read}) => AppNotificationItem(
        id: id,
        title: title,
        message: message,
        timestampIso: timestampIso,
        read: read ?? this.read,
      );
}

const String estimateDeveloperCredit = 'Created & Developed by Abhay Gaikwad ♥️';
const String estimateDeveloperCreditAscii = 'Created & Developed by Abhay Gaikwad';
