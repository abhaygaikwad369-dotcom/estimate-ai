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
import '../../interior/interior_studio_view.dart';
import '../../materials/materials_view.dart';
import '../../notes/notes_view.dart';
import '../../projects/projects_view.dart';
import '../../reports/reports_view.dart';
import '../../settings/settings_about_view.dart';
import '../../settings/theme_customiser_view.dart';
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
  interiorDesign('Interior Studio', Icons.chair_outlined),
  exteriorDesign('Exterior Design', Icons.park_outlined),
  drawingAnalysis('Drawing & Plan Prep', Icons.architecture_outlined),
  pdfReports('Reports & PDF', Icons.description_outlined),
  savedProjects('Saved Projects', Icons.bookmark_border),
  projectHistory('Project History', Icons.history_outlined),
  customers('Profile & Support', Icons.person_outline),
  themes('Themes & Appearance', Icons.palette_outlined),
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
    EstimateModuleRoute.themes,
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
        EstimateModuleRoute.interiorDesign ||
        EstimateModuleRoute.aiEstimation ||
        EstimateModuleRoute.drawingAnalysis =>
          2,
        EstimateModuleRoute.boqGenerator ||
        EstimateModuleRoute.costCalculator ||
        EstimateModuleRoute.labourCalculator ||
        EstimateModuleRoute.pdfReports =>
          3,
        _ => 4,
      };
    });
  }

  String _fmtCompactMoney(double inr) {
    final isUsd = widget.state.settings.currency == '\$';
    final val = isUsd ? inr / 84.0 : inr;
    final sym = isUsd ? '\$' : '₹';
    if (val >= 10000000 && !isUsd) {
      return '$sym${(val / 10000000).toStringAsFixed(2)} Cr';
    }
    if (val >= 100000 && !isUsd) {
      return '$sym${(val / 100000).toStringAsFixed(2)} L';
    }
    if (val >= 1000000 && isUsd) {
      return '$sym${(val / 1000000).toStringAsFixed(2)}M';
    }
    if (val >= 1000) {
      return '$sym${(val / 1000).toStringAsFixed(1)}K';
    }
    return '$sym${val.toStringAsFixed(0)}';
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
    final accent = Theme.of(context).colorScheme.primary;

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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('ESTIMATE AI', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                          Text('Construction & Interior AI', style: TextStyle(fontSize: 11, color: accent)),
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
                    style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, letterSpacing: 0.4),
                  ),
                  if (isHome)
                    const Text(
                      'Smart Construction & Interior Platform',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10.8, color: Colors.grey),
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
            tooltip: 'Theme customisation',
            icon: const Icon(Icons.palette_outlined),
            onPressed: () => _openModule(EstimateModuleRoute.themes),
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
              _openModule(EstimateModuleRoute.interiorDesign);
            case 3:
              _openModule(EstimateModuleRoute.boqGenerator);
            case 4:
              _openModule(EstimateModuleRoute.customers);
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.folder_outlined), label: 'Projects'),
          NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), label: 'AI Studio'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'Estimates'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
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
      EstimateModuleRoute.interiorDesign => InteriorStudioView(key: const ValueKey('int_studio'), state: widget.state),
      EstimateModuleRoute.exteriorDesign => DesignEstimationView(key: const ValueKey('des_ext'), state: widget.state, initialMode: 1),
      EstimateModuleRoute.drawingAnalysis => DesignEstimationView(key: const ValueKey('des_plan'), state: widget.state, initialMode: 2),
      EstimateModuleRoute.pdfReports => ReportsView(state: widget.state),
      EstimateModuleRoute.customers => CustomersSupportView(state: widget.state),
      EstimateModuleRoute.themes => ThemeCustomiserView(state: widget.state),
      EstimateModuleRoute.settings => SettingsView(state: widget.state),
      EstimateModuleRoute.about => AboutEstimateAiView(state: widget.state),
    };
  }

  Widget _buildDashboardHome() {
    final accent = Theme.of(context).colorScheme.primary;
    final projects = widget.state.projects;
    final totalPrj = projects.length;
    final activePrj = projects
        .where((p) => !p.archived && p.status != ProjectStatus.completed && p.status != ProjectStatus.cancelled)
        .length;
    final completedPrj = projects.where((p) => p.status == ProjectStatus.completed).length;
    final pendingEst = projects.where((p) => p.status == ProjectStatus.estimation || p.status == ProjectStatus.planning).length +
        widget.state.interiorConcepts.length;
    final portfolioVal = widget.state.totalEstimatedPortfolioValue;
    final greetingName = widget.state.profile.fullName.trim();
    final avgProgress = projects.isEmpty
        ? 0.0
        : projects.fold<double>(0, (s, p) => s + p.progressPercent) / projects.length;

    final favRoutes = _dashboardModules
        .where((m) => widget.state.favouriteModules.contains(m.name))
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 26),
      children: [
        // Welcome Hero Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greetingName.isEmpty
                      ? 'Welcome to Estimate AI'
                      : 'Welcome back, $greetingName',
                  style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 5),
                Text(
                  '$totalPrj projects · ${widget.state.boqItems.length} BOQ items · ${widget.state.interiorConcepts.length} interior concepts',
                  style: const TextStyle(fontSize: 12.2, color: Colors.grey),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => _openModule(EstimateModuleRoute.interiorDesign),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: accent.withValues(alpha: 0.45)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.auto_awesome, size: 14, color: accent),
                            const SizedBox(width: 5),
                            Text(
                              'AI Interior Studio',
                              style: TextStyle(color: accent, fontWeight: FontWeight.w700, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => _openModule(EstimateModuleRoute.aiEstimation),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: EstimateColors.emerald.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: EstimateColors.emerald.withValues(alpha: 0.45)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.psychology_outlined, size: 14, color: EstimateColors.emerald),
                            SizedBox(width: 5),
                            Text(
                              'AI Estimation',
                              style: TextStyle(color: EstimateColors.emerald, fontWeight: FontWeight.w700, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // 5 KPI Cards (Part 4)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _kpiCard('Total Projects', '$totalPrj', Icons.folder_copy_outlined, accent),
              _kpiCard('Active Projects', '$activePrj', Icons.play_circle_outline, EstimateColors.emerald),
              _kpiCard('Completed', '$completedPrj', Icons.check_circle_outline, Colors.blue),
              _kpiCard('Pending Est.', '$pendingEst', Icons.pending_actions_outlined, EstimateColors.amber),
              _kpiCard('Est. Value', _fmtCompactMoney(portfolioVal), Icons.account_balance_wallet_outlined, accent),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 6 Quick Actions (Part 4)
        const Text('Quick Actions', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.24,
          children: [
            _quickAction('New Project', Icons.create_new_folder_outlined, EstimateModuleRoute.newProject),
            _quickAction('Create Estimate', Icons.calculate_outlined, EstimateModuleRoute.costCalculator),
            _quickAction('Upload Image', Icons.photo_camera_outlined, EstimateModuleRoute.drawingAnalysis),
            _quickAction('Material Calc', Icons.inventory_2_outlined, EstimateModuleRoute.materialList),
            _quickAction('Interior Design', Icons.chair_outlined, EstimateModuleRoute.interiorDesign),
            _quickAction('Generate BOQ', Icons.receipt_long_outlined, EstimateModuleRoute.boqGenerator),
          ],
        ),
        const SizedBox(height: 14),

        // Progress Overview & Reports Quick Access
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text('Project Progress Overview', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                    ),
                    Text('${(avgProgress * 100).round()}%', style: TextStyle(fontWeight: FontWeight.w800, color: accent)),
                  ],
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: projects.isEmpty ? 0.0 : avgProgress.clamp(0.0, 1.0),
                  minHeight: 7,
                  borderRadius: BorderRadius.circular(6),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton.icon(
                      onPressed: () => _openModule(EstimateModuleRoute.pdfReports),
                      icon: const Icon(Icons.picture_as_pdf_outlined, size: 16),
                      label: const Text('Saved Reports & PDF', style: TextStyle(fontSize: 12)),
                    ),
                    TextButton.icon(
                      onPressed: () => _openModule(EstimateModuleRoute.themes),
                      icon: const Icon(Icons.palette_outlined, size: 16),
                      label: const Text('Themes (8)', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        if (favRoutes.isNotEmpty) ...[
          const SizedBox(height: 12),
          const Text('Favourite Tools', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: favRoutes
                .map(
                  (m) => ActionChip(
                    avatar: Icon(m.icon, size: 16, color: accent),
                    label: Text(m.title, style: const TextStyle(fontSize: 11.8)),
                    onPressed: () => _openModule(m),
                  ),
                )
                .toList(),
          ),
        ],

        if (projects.isNotEmpty || widget.state.interiorConcepts.isNotEmpty) ...[
          const SizedBox(height: 14),
          const Text('Recent Activity', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          ...projects.take(2).map(
                (p) => Card(
                  margin: const EdgeInsets.only(bottom: 6),
                  child: ListTile(
                    dense: true,
                    leading: const Icon(Icons.folder_outlined),
                    title: Text(p.projectName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    subtitle: Text('${p.status.label} · ${(p.progressPercent * 100).round()}% · ${p.clientName}', style: const TextStyle(fontSize: 11.2)),
                    trailing: Text(_fmtCompactMoney(p.estimatedProjectCost), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    onTap: () => _openModule(EstimateModuleRoute.myProjects),
                  ),
                ),
              ),
          ...widget.state.interiorConcepts.take(2).map(
                (c) => Card(
                  margin: const EdgeInsets.only(bottom: 6),
                  child: ListTile(
                    dense: true,
                    leading: Icon(Icons.chair_outlined, color: accent),
                    title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    subtitle: Text('${c.style.label} · ${c.tier.label} · ${c.dimensions.floorAreaSqFt.toStringAsFixed(0)} sq ft', style: const TextStyle(fontSize: 11.2)),
                    trailing: Text(_fmtCompactMoney(c.costBreakdown.totalProjectCost), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    onTap: () => _openModule(EstimateModuleRoute.interiorDesign),
                  ),
                ),
              ),
        ],

        const SizedBox(height: 14),
        const Text('All Modules', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _dashboardModules.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.42,
          ),
          itemBuilder: (ctx, i) {
            final mod = _dashboardModules[i];
            final isFav = widget.state.favouriteModules.contains(mod.name);
            return Card(
              margin: EdgeInsets.zero,
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => _openModule(mod),
                child: Padding(
                  padding: const EdgeInsets.all(13),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(mod.icon, size: 22, color: accent),
                          const Spacer(),
                          InkWell(
                            onTap: () => widget.state.toggleFavouriteModule(mod.name),
                            child: Icon(
                              isFav ? Icons.star : Icons.star_border,
                              size: 18,
                              color: isFav ? EstimateColors.goldPrimary : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        mod.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.8,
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

  Widget _kpiCard(String label, String value, IconData icon, Color color) => Container(
        width: 124,
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(height: 6),
            Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.6, color: Colors.grey)),
          ],
        ),
      );

  Widget _quickAction(String label, IconData icon, EstimateModuleRoute route) => Card(
        margin: EdgeInsets.zero,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _openModule(route),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 5),
                Text(
                  label,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10.8, fontWeight: FontWeight.w700, height: 1.15),
                ),
              ],
            ),
          ),
        ),
      );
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
