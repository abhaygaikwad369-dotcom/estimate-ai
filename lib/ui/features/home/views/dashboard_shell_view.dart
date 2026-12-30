import 'package:material_ui/material_ui.dart';
import '../../../../data/services/update_service.dart';
import '../../../../domain/models/project_models.dart';
import '../../../core/app_state.dart';
import '../../../core/estimate_theme.dart';
import '../../../core/house_logo_mark.dart';
import '../../ai/ai_assistant_view.dart';
import '../../boq/boq_cost_view.dart';
import '../../customers/customers_support_view.dart';
import '../../design/design_estimation_view.dart';
import '../../materials/materials_view.dart';
import '../../notes/notes_view.dart';
import '../../projects/projects_view.dart';
import '../../reports/reports_view.dart';
import '../../settings/settings_about_view.dart';
import '../../structures/structure_types_view.dart';

enum EstimateModuleRoute {
  dashboard('ESTIMATE AI', Icons.dashboard_outlined),
  newProject('New Project', Icons.create_new_folder_outlined),
  myProjects('My Projects', Icons.folder_outlined),
  aiEstimation('AI Estimation', Icons.auto_awesome_outlined),
  materialList('Material List', Icons.inventory_2_outlined),
  projectNotes('Project Notes', Icons.note_alt_outlined),
  structureTypes('Structure Types', Icons.apartment_outlined),
  boqGenerator('BOQ Generator', Icons.receipt_long_outlined),
  costCalculator('Cost Calculator', Icons.calculate_outlined),
  labourCalculator('Labour Calculator', Icons.engineering_outlined),
  interiorDesign('Interior Design', Icons.chair_outlined),
  exteriorDesign('Exterior Design', Icons.park_outlined),
  drawingAnalysis('Drawing & Plan Prep', Icons.architecture_outlined),
  pdfReports('Reports & PDF', Icons.description_outlined),
  savedProjects('Saved Projects', Icons.bookmark_border),
  projectHistory('Project History', Icons.history_outlined),
  customers('Customers & Support', Icons.groups_outlined),
  settings('Settings', Icons.settings_outlined),
  about('About Estimate AI', Icons.info_outline);

  const EstimateModuleRoute(this.title, this.icon);
  final String title;
  final IconData icon;
}

class DashboardShellView extends StatefulWidget {
  const DashboardShellView({super.key, required this.state});

  final EstimateAppState state;

  @override
  State<DashboardShellView> createState() => _DashboardShellViewState();
}

class _DashboardShellViewState extends State<DashboardShellView> {
  EstimateModuleRoute _route = EstimateModuleRoute.dashboard;
  int _bottomIndex = 0;

  static const _dashboardModules = [
    EstimateModuleRoute.newProject,
    EstimateModuleRoute.myProjects,
    EstimateModuleRoute.aiEstimation,
    EstimateModuleRoute.materialList,
    EstimateModuleRoute.projectNotes,
    EstimateModuleRoute.structureTypes,
    EstimateModuleRoute.boqGenerator,
    EstimateModuleRoute.costCalculator,
    EstimateModuleRoute.labourCalculator,
    EstimateModuleRoute.interiorDesign,
    EstimateModuleRoute.exteriorDesign,
    EstimateModuleRoute.drawingAnalysis,
    EstimateModuleRoute.pdfReports,
    EstimateModuleRoute.savedProjects,
    EstimateModuleRoute.projectHistory,
    EstimateModuleRoute.customers,
    EstimateModuleRoute.settings,
    EstimateModuleRoute.about,
  ];

  void _openModule(EstimateModuleRoute route) {
    setState(() {
      _route = route;
      _bottomIndex = switch (route) {
        EstimateModuleRoute.dashboard => 0,
        EstimateModuleRoute.myProjects ||
        EstimateModuleRoute.newProject ||
        EstimateModuleRoute.savedProjects ||
        EstimateModuleRoute.projectHistory =>
          1,
        EstimateModuleRoute.materialList => 2,
        EstimateModuleRoute.boqGenerator ||
        EstimateModuleRoute.costCalculator ||
        EstimateModuleRoute.labourCalculator =>
          3,
        _ => 4,
      };
    });
  }

  void _openNotifications() {
    widget.state.markAllNotificationsRead();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Notifications'),
        content: SizedBox(
          width: 320,
          child: ListView(
            shrinkWrap: true,
            children: widget.state.notifications
                .map(
                  (n) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(n.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    subtitle: Text('${n.message}\n${n.timestampIso}', style: const TextStyle(fontSize: 11.5)),
                  ),
                )
                .toList(),
          ),
        ),
        actions: [FilledButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Done'))],
      ),
    );
  }

  void _openQuickSearch() {
    showDialog<EstimateModuleRoute>(
      context: context,
      builder: (_) => const _QuickSearchDialog(modules: _dashboardModules),
    ).then((picked) {
      if (picked != null && mounted) _openModule(picked);
    });
  }

  @override
  Widget build(BuildContext context) {
    final unread = widget.state.unreadNotificationCount;
    final isHome = _route == EstimateModuleRoute.dashboard;

    return Scaffold(
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const HouseLogoMark(size: 38),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ESTIMATE AI', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                          Text('Smart Construction Platform', style: TextStyle(fontSize: 11, color: EstimateColors.goldPrimary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.dashboard_outlined),
                      title: const Text('Dashboard Home'),
                      selected: isHome,
                      onTap: () {
                        Navigator.of(context).pop();
                        _openModule(EstimateModuleRoute.dashboard);
                      },
                    ),
                    ..._dashboardModules.map((m) => ListTile(
                          dense: true,
                          leading: Icon(m.icon, size: 20),
                          title: Text(m.title),
                          selected: _route == m,
                          onTap: () {
                            Navigator.of(context).pop();
                            _openModule(m);
                          },
                        )),
                  ],
                ),
              ),
              const Divider(height: 1),
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  '$estimateDeveloperCredit\nv$currentEstimateVersionName',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ),
            ],
          ),
        ),
      ),
      appBar: AppBar(
        titleSpacing: 4,
        title: Row(
          children: [
            if (isHome) ...[
              const HouseLogoMark(size: 28),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _route.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                  ),
                  if (isHome)
                    const Text(
                      'Smart Construction Platform',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'Search modules',
            icon: const Icon(Icons.search),
            onPressed: _openQuickSearch,
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'Notifications',
            icon: Badge(
              isLabelVisible: unread > 0,
              label: Text('$unread'),
              child: const Icon(Icons.notifications_none_outlined),
            ),
            onPressed: _openNotifications,
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'Customer profile',
            icon: const Icon(Icons.person_outline),
            onPressed: () => _openModule(EstimateModuleRoute.customers),
          ),
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _bottomIndex,
        onDestinationSelected: (i) {
          switch (i) {
            case 0:
              _openModule(EstimateModuleRoute.dashboard);
            case 1:
              _openModule(EstimateModuleRoute.myProjects);
            case 2:
              _openModule(EstimateModuleRoute.materialList);
            case 3:
              _openModule(EstimateModuleRoute.boqGenerator);
            case 4:
              _openModule(EstimateModuleRoute.settings);
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.folder_outlined), label: 'Projects'),
          NavigationDestination(icon: Icon(Icons.inventory_2_outlined), label: 'Materials'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'BOQ'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'More'),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return switch (_route) {
      EstimateModuleRoute.dashboard => _buildDashboardHome(),
      EstimateModuleRoute.newProject => ProjectsView(key: const ValueKey('prj_new'), state: widget.state, openCreateOnInit: true),
      EstimateModuleRoute.myProjects ||
      EstimateModuleRoute.savedProjects =>
        ProjectsView(key: const ValueKey('prj_all'), state: widget.state),
      EstimateModuleRoute.projectHistory =>
        ProjectsView(key: const ValueKey('prj_hist'), state: widget.state, showArchivedOnly: true),
      EstimateModuleRoute.aiEstimation => AiAssistantView(state: widget.state),
      EstimateModuleRoute.materialList => MaterialsView(state: widget.state),
      EstimateModuleRoute.projectNotes => NotesView(state: widget.state),
      EstimateModuleRoute.structureTypes => const StructureTypesView(),
      EstimateModuleRoute.costCalculator => BoqCostView(key: const ValueKey('boq_cost'), state: widget.state, initialSubTab: 0),
      EstimateModuleRoute.boqGenerator => BoqCostView(key: const ValueKey('boq_gen'), state: widget.state, initialSubTab: 1),
      EstimateModuleRoute.labourCalculator => BoqCostView(key: const ValueKey('boq_lab'), state: widget.state, initialSubTab: 2),
      EstimateModuleRoute.interiorDesign => DesignEstimationView(key: const ValueKey('des_int'), state: widget.state, initialMode: 0),
      EstimateModuleRoute.exteriorDesign => DesignEstimationView(key: const ValueKey('des_ext'), state: widget.state, initialMode: 1),
      EstimateModuleRoute.drawingAnalysis => DesignEstimationView(key: const ValueKey('des_plan'), state: widget.state, initialMode: 2),
      EstimateModuleRoute.pdfReports => ReportsView(state: widget.state),
      EstimateModuleRoute.customers => CustomersSupportView(state: widget.state),
      EstimateModuleRoute.settings => SettingsView(state: widget.state),
      EstimateModuleRoute.about => AboutEstimateAiView(state: widget.state),
    };
  }

  /// Directly inspired by the user's attached screenshot layout with our navy/gold brand.
  Widget _buildDashboardHome() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome to Estimate AI',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  'Manage your construction projects and estimates. (${widget.state.projects.length} projects · ${widget.state.boqItems.length} BOQ items)',
                  style: const TextStyle(fontSize: 12.5, color: Colors.grey),
                ),
                const SizedBox(height: 12),
                InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => _openModule(EstimateModuleRoute.aiEstimation),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: EstimateColors.emerald.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: EstimateColors.emerald.withValues(alpha: 0.45),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.auto_awesome, size: 14, color: EstimateColors.emerald),
                        SizedBox(width: 5),
                        Text(
                          'AI Estimation',
                          style: TextStyle(
                            color: EstimateColors.emerald,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _dashboardModules.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.38,
          ),
          itemBuilder: (ctx, i) {
            final mod = _dashboardModules[i];
            return Card(
              margin: EdgeInsets.zero,
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => _openModule(mod),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(
                        mod.icon,
                        size: 24,
                        color: isDark ? EstimateColors.goldLight : EstimateColors.navyBase,
                      ),
                      Text(
                        mod.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _QuickSearchDialog extends StatefulWidget {
  const _QuickSearchDialog({required this.modules});

  final List<EstimateModuleRoute> modules;

  @override
  State<_QuickSearchDialog> createState() => _QuickSearchDialogState();
}

class _QuickSearchDialogState extends State<_QuickSearchDialog> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _ctrl.text.trim().toLowerCase();
    final matches = widget.modules
        .where((m) => q.isEmpty || m.title.toLowerCase().contains(q))
        .toList();
    return AlertDialog(
      title: const Text('Quick Search Modules'),
      content: SizedBox(
        width: 320,
        height: 300,
        child: Column(
          children: [
            TextField(
              controller: _ctrl,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Search (e.g. BOQ, Material, Notes)',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                children: matches
                    .map(
                      (m) => ListTile(
                        leading: Icon(m.icon),
                        title: Text(m.title),
                        onTap: () => Navigator.of(context).pop(m),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
