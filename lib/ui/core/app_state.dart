import 'package:flutter/foundation.dart';
import '../../data/repositories/local_store.dart';
import '../../data/services/update_service.dart';
import '../../domain/models/estimate_models.dart';
import '../../domain/models/material_catalog.dart';
import '../../domain/models/project_models.dart';

class EstimateAppState extends ChangeNotifier {
  EstimateAppState({
    LocalStore? store,
    UpdateService? updateService,
  })  : _store = store ?? LocalStore(),
        updateService = updateService ?? UpdateService();

  final LocalStore _store;
  final UpdateService updateService;

  bool loaded = false;
  String lastSavedLabel = 'Not saved yet';

  String activeProjectName = 'Residential Villa Phase 1';
  String activeClientName = 'Client Name';

  final List<ProjectRecord> projects = [];
  List<MaterialItem> materials = buildDefaultMaterialCatalog();
  final List<ProjectNote> notes = [];
  final List<EstimateLineItem> boqItems = [];
  final List<LabourRecord> labourRecords = [];
  final List<AppNotificationItem> notifications = [
    AppNotificationItem(
      id: 'welcome',
      title: 'Welcome to Estimate AI v$currentEstimateVersionName',
      message:
          'All 18 modules are ready offline. Use Settings to configure currency, GST, and PDF developer credit.',
      timestampIso: DateTime.now().toIso8601String().split('T').first,
    ),
  ];

  CustomerProfile profile = const CustomerProfile();
  AppSettings settings = const AppSettings();

  int get unreadNotificationCount => notifications.where((n) => !n.read).length;

  EstimateSummary get activeBoqSummary => computeEstimateSummary(
        items: boqItems,
        contingencyPercent: settings.defaultContingencyPercent,
        gstPercent: settings.defaultGstPercent,
      );

  double get labourTotal =>
      labourRecords.fold<double>(0, (s, l) => s + l.totalCost);

  Future<void> initialize() async {
    final snap = await _store.load();
    projects
      ..clear()
      ..addAll(snap.projects);
    materials = snap.materials;
    notes
      ..clear()
      ..addAll(snap.notes);
    boqItems
      ..clear()
      ..addAll(snap.activeBoqItems);
    labourRecords
      ..clear()
      ..addAll(snap.labourRecords);
    profile = snap.profile;
    settings = snap.settings;
    loaded = true;
    lastSavedLabel = 'Loaded local workspace';
    notifyListeners();
  }

  Future<bool> saveNow() async {
    final ok = await _store.save(
      EstimateWorkspaceSnapshot(
        projects: projects,
        materials: materials,
        notes: notes,
        activeBoqItems: boqItems,
        labourRecords: labourRecords,
        profile: profile,
        settings: settings,
      ),
    );
    final hh = DateTime.now().hour.toString().padLeft(2, '0');
    final mm = DateTime.now().minute.toString().padLeft(2, '0');
    lastSavedLabel = ok ? 'Saved locally at $hh:$mm' : 'Save failed — in memory';
    notifyListeners();
    return ok;
  }

  void _autoSave() {
    saveNow();
  }

  void pushNotification(String title, String message) {
    notifications.insert(
      0,
      AppNotificationItem(
        id: '${DateTime.now().microsecondsSinceEpoch}',
        title: title,
        message: message,
        timestampIso: DateTime.now().toIso8601String().split('T').first,
      ),
    );
    notifyListeners();
  }

  void markAllNotificationsRead() {
    for (var i = 0; i < notifications.length; i++) {
      notifications[i] = notifications[i].copyWith(read: true);
    }
    notifyListeners();
  }

  // Settings & theme
  void updateSettings(AppSettings next) {
    settings = next;
    notifyListeners();
    _autoSave();
  }

  void toggleTheme() =>
      updateSettings(settings.copyWith(darkMode: !settings.darkMode));

  void toggleCurrency() => updateSettings(
        settings.copyWith(currency: settings.currency == '₹' ? '\$' : '₹'),
      );

  // Profile
  void updateProfile(CustomerProfile next) {
    profile = next;
    notifyListeners();
    _autoSave();
  }

  // Projects
  void upsertProject(ProjectRecord record) {
    final idx = projects.indexWhere((p) => p.id == record.id);
    if (idx >= 0) {
      projects[idx] = record;
    } else {
      projects.insert(0, record);
      pushNotification('Project Created', '"${record.projectName}" added to My Projects.');
    }
    notifyListeners();
    _autoSave();
  }

  void duplicateProject(ProjectRecord record) {
    final copy = record.copyWith(
      id: 'PRJ-${DateTime.now().millisecondsSinceEpoch % 1000000}',
      projectName: '${record.projectName} (Copy)',
      status: ProjectStatus.planning,
      archived: false,
    );
    projects.insert(0, copy);
    notifyListeners();
    _autoSave();
  }

  void deleteProject(String id) {
    projects.removeWhere((p) => p.id == id);
    notifyListeners();
    _autoSave();
  }

  void loadProjectIntoBoq(ProjectRecord p) {
    activeProjectName = p.projectName;
    activeClientName = p.clientName;
    boqItems
      ..clear()
      ..addAll(p.boqItems);
    labourRecords
      ..clear()
      ..addAll(p.labourRecords);
    settings = settings.copyWith(
      currency: p.currency,
      defaultContingencyPercent: p.contingencyPercent,
      defaultGstPercent: p.gstPercent,
    );
    notifyListeners();
    _autoSave();
  }

  void saveActiveBoqAsProject() {
    final id = 'PRJ-${DateTime.now().millisecondsSinceEpoch % 1000000}';
    final rec = ProjectRecord(
      id: id,
      projectName: activeProjectName.trim().isEmpty
          ? 'Estimate Project'
          : activeProjectName.trim(),
      classification: ProjectClassification.residential,
      status: ProjectStatus.estimation,
      clientName:
          activeClientName.trim().isEmpty ? 'Client' : activeClientName.trim(),
      createdDateIso: DateTime.now().toIso8601String().split('T').first,
      contingencyPercent: settings.defaultContingencyPercent,
      gstPercent: settings.defaultGstPercent,
      currency: settings.currency,
      estimatedBudget: activeBoqSummary.grandTotal + labourTotal,
      boqItems: List<EstimateLineItem>.from(boqItems),
      labourRecords: List<LabourRecord>.from(labourRecords),
      progressPercent: 0.40,
    );
    upsertProject(rec);
  }

  // BOQ
  void addBoqItem(EstimateLineItem item) {
    boqItems.add(item);
    notifyListeners();
    _autoSave();
  }

  void updateBoqItem(EstimateLineItem item) {
    final idx = boqItems.indexWhere((x) => x.id == item.id);
    if (idx >= 0) {
      boqItems[idx] = item;
      notifyListeners();
      _autoSave();
    }
  }

  void removeBoqItem(String id) {
    boqItems.removeWhere((x) => x.id == id);
    notifyListeners();
    _autoSave();
  }

  // Labour
  void addLabourRecord(LabourRecord record) {
    labourRecords.insert(0, record);
    notifyListeners();
    _autoSave();
  }

  void removeLabourRecord(String id) {
    labourRecords.removeWhere((x) => x.id == id);
    notifyListeners();
    _autoSave();
  }

  // Materials
  void upsertMaterial(MaterialItem item) {
    final idx = materials.indexWhere((m) => m.id == item.id);
    if (idx >= 0) {
      materials[idx] = item;
    } else {
      materials.insert(0, item);
    }
    notifyListeners();
    _autoSave();
  }

  void deleteCustomMaterial(String id) {
    materials.removeWhere((m) => m.id == id && m.isCustom);
    notifyListeners();
    _autoSave();
  }

  // Notes
  void upsertNote(ProjectNote note) {
    final idx = notes.indexWhere((n) => n.id == note.id);
    if (idx >= 0) {
      notes[idx] = note;
    } else {
      notes.insert(0, note);
    }
    notifyListeners();
    _autoSave();
  }

  void deleteNote(String id) {
    notes.removeWhere((n) => n.id == id);
    notifyListeners();
    _autoSave();
  }

  Future<void> deleteAllLocalData() async {
    await _store.clearAll();
    projects.clear();
    materials = buildDefaultMaterialCatalog();
    notes.clear();
    boqItems.clear();
    labourRecords.clear();
    profile = const CustomerProfile();
    settings = const AppSettings();
    activeProjectName = 'Residential Villa Phase 1';
    activeClientName = 'Client Name';
    lastSavedLabel = 'Local data cleared';
    notifyListeners();
  }
}
