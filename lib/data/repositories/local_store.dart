import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/estimate_models.dart';
import '../../domain/models/material_catalog.dart';
import '../../domain/models/project_models.dart';
import '../../ui/core/app_diagnostics.dart';

class EstimateWorkspaceSnapshot {
  const EstimateWorkspaceSnapshot({
    required this.projects,
    required this.materials,
    required this.notes,
    required this.activeBoqItems,
    required this.labourRecords,
    required this.profile,
    required this.settings,
  });

  final List<ProjectRecord> projects;
  final List<MaterialItem> materials;
  final List<ProjectNote> notes;
  final List<EstimateLineItem> activeBoqItems;
  final List<LabourRecord> labourRecords;
  final CustomerProfile profile;
  final AppSettings settings;
}

class LocalStore {
  static const _kProjects = 'ea_v2_projects';
  static const _kMaterials = 'ea_v2_materials';
  static const _kNotes = 'ea_v2_notes';
  static const _kBoq = 'ea_v2_boq';
  static const _kLabour = 'ea_v2_labour';
  static const _kProfile = 'ea_v2_profile';
  static const _kSettings = 'ea_v2_settings';

  Future<EstimateWorkspaceSnapshot> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      List<T> readList<T>(String key, T Function(Map<String, dynamic>) fromJson) {
        final raw = prefs.getString(key);
        if (raw == null || raw.isEmpty) return [];
        final decoded = jsonDecode(raw);
        if (decoded is! List) return [];
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(fromJson)
            .toList();
      }

      final materials = readList(_kMaterials, MaterialItem.fromJson);
      final rawProfile = prefs.getString(_kProfile);
      final rawSettings = prefs.getString(_kSettings);

      return EstimateWorkspaceSnapshot(
        projects: readList(_kProjects, ProjectRecord.fromJson),
        materials:
            materials.isEmpty ? buildDefaultMaterialCatalog() : materials,
        notes: readList(_kNotes, ProjectNote.fromJson),
        activeBoqItems: readList(_kBoq, EstimateLineItem.fromJson),
        labourRecords: readList(_kLabour, LabourRecord.fromJson),
        profile: rawProfile == null
            ? const CustomerProfile()
            : CustomerProfile.fromJson(
                jsonDecode(rawProfile) as Map<String, dynamic>,
              ),
        settings: rawSettings == null
            ? const AppSettings()
            : AppSettings.fromJson(
                jsonDecode(rawSettings) as Map<String, dynamic>,
              ),
      );
    } catch (e, stack) {
      AppDiagnostics.instance.record(
        source: 'local_store',
        level: AppLogSeverity.warning,
        message: 'Local persistence fallback to defaults: $e',
        stackTrace: stack,
      );
      return EstimateWorkspaceSnapshot(
        projects: const [],
        materials: buildDefaultMaterialCatalog(),
        notes: const [],
        activeBoqItems: const [],
        labourRecords: const [],
        profile: const CustomerProfile(),
        settings: const AppSettings(),
      );
    }
  }

  Future<bool> save(EstimateWorkspaceSnapshot snapshot) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _kProjects,
        jsonEncode(snapshot.projects.map((e) => e.toJson()).toList()),
      );
      await prefs.setString(
        _kMaterials,
        jsonEncode(snapshot.materials.map((e) => e.toJson()).toList()),
      );
      await prefs.setString(
        _kNotes,
        jsonEncode(snapshot.notes.map((e) => e.toJson()).toList()),
      );
      await prefs.setString(
        _kBoq,
        jsonEncode(snapshot.activeBoqItems.map((e) => e.toJson()).toList()),
      );
      await prefs.setString(
        _kLabour,
        jsonEncode(snapshot.labourRecords.map((e) => e.toJson()).toList()),
      );
      await prefs.setString(_kProfile, jsonEncode(snapshot.profile.toJson()));
      await prefs.setString(_kSettings, jsonEncode(snapshot.settings.toJson()));
      return true;
    } catch (e, stack) {
      AppDiagnostics.instance.record(
        source: 'local_store',
        level: AppLogSeverity.error,
        message: 'Failed to save workspace locally: $e',
        stackTrace: stack,
      );
      return false;
    }
  }

  Future<void> clearAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final key in [
        _kProjects,
        _kMaterials,
        _kNotes,
        _kBoq,
        _kLabour,
        _kProfile,
        _kSettings,
      ]) {
        await prefs.remove(key);
      }
      AppDiagnostics.instance.record(
        source: 'local_store',
        message: 'All local user data deleted.',
      );
    } catch (e) {
      AppDiagnostics.instance.record(
        source: 'local_store',
        level: AppLogSeverity.warning,
        message: 'Clear storage warning: $e',
      );
    }
  }
}
