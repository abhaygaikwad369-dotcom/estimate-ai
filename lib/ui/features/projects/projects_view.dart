import 'package:material_ui/material_ui.dart';
import '../../../domain/models/project_models.dart';
import '../../core/app_state.dart';
import '../../core/dialog_helpers.dart';
import '../../core/estimate_theme.dart';

class ProjectsView extends StatefulWidget {
  const ProjectsView({
    super.key,
    required this.state,
    this.showArchivedOnly = false,
    this.openCreateOnInit = false,
  });

  final EstimateAppState state;
  final bool showArchivedOnly;
  final bool openCreateOnInit;

  @override
  State<ProjectsView> createState() => _ProjectsViewState();
}

class _ProjectsViewState extends State<ProjectsView> {
  final _searchCtrl = TextEditingController();
  ProjectClassification? _classFilter;
  ProjectStatus? _statusFilter;
  bool _newestFirst = true;

  @override
  void initState() {
    super.initState();
    if (widget.openCreateOnInit) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openEditor(null);
      });
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openEditor(ProjectRecord? existing) async {
    final nameCtrl = TextEditingController(text: existing?.projectName ?? '');
    final clientCtrl = TextEditingController(text: existing?.clientName ?? '');
    final phoneCtrl = TextEditingController(text: existing?.clientPhone ?? '');
    final emailCtrl = TextEditingController(text: existing?.clientEmail ?? '');
    final addrCtrl = TextEditingController(text: existing?.siteAddress ?? '');
    final cityCtrl = TextEditingController(text: existing?.city ?? '');
    final stateCtrl = TextEditingController(text: existing?.state ?? '');
    final pinCtrl = TextEditingController(text: existing?.pinCode ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final targetDateCtrl =
        TextEditingController(text: existing?.expectedCompletionIso ?? '');
    final plotCtrl =
        TextEditingController(text: (existing?.plotAreaSqFt ?? 0).toString());
    final builtCtrl =
        TextEditingController(text: (existing?.builtUpAreaSqFt ?? 0).toString());
    final carpetCtrl =
        TextEditingController(text: (existing?.carpetAreaSqFt ?? 0).toString());
    final plinthCtrl =
        TextEditingController(text: (existing?.plinthAreaSqFt ?? 0).toString());
    final floorsCtrl =
        TextEditingController(text: (existing?.floors ?? 1).toString());
    final heightCtrl = TextEditingController(
      text: (existing?.buildingHeightFt ?? 10).toString(),
    );
    final roomsCtrl =
        TextEditingController(text: (existing?.rooms ?? 0).toString());
    final bathCtrl =
        TextEditingController(text: (existing?.bathrooms ?? 0).toString());
    final structCtrl =
        TextEditingController(text: existing?.structuralSystem ?? 'RCC Framed');
    final foundCtrl = TextEditingController(
      text: existing?.foundationType ?? 'Isolated Footing',
    );
    final roofCtrl = TextEditingController(
      text: existing?.roofType ?? 'Conventional RCC Slab',
    );
    final wallCtrl =
        TextEditingController(text: existing?.wallType ?? 'AAC Blocks');
    final floorTypeCtrl =
        TextEditingController(text: existing?.flooringType ?? 'Vitrified Tiles');
    final estBudgetCtrl = TextEditingController(
      text: (existing?.estimatedBudget ?? 0).toString(),
    );
    final matBudgetCtrl = TextEditingController(
      text: (existing?.materialBudget ?? 0).toString(),
    );
    final labBudgetCtrl = TextEditingController(
      text: (existing?.labourBudget ?? 0).toString(),
    );
    final eqpBudgetCtrl = TextEditingController(
      text: (existing?.equipmentBudget ?? 0).toString(),
    );
    final trpBudgetCtrl = TextEditingController(
      text: (existing?.transportBudget ?? 0).toString(),
    );
    final spentCtrl = TextEditingController(
      text: (existing?.actualExpenditure ?? 0).toString(),
    );
    final docCtrl = TextEditingController();

    var cls = existing?.classification ?? ProjectClassification.residential;
    var status = existing?.status ?? ProjectStatus.planning;
    var progress = existing?.progressPercent ?? status.defaultProgress;
    final docs = List<ProjectDocumentRef>.from(existing?.documents ?? const []);

    final saved = await showDialog<ProjectRecord>(
      context: context,
      builder: (ctx) => DialogControllerScope(
        controllers: [
          nameCtrl, clientCtrl, phoneCtrl, emailCtrl, addrCtrl, cityCtrl, stateCtrl, pinCtrl,
          descCtrl, targetDateCtrl, plotCtrl, builtCtrl, carpetCtrl, plinthCtrl, floorsCtrl,
          heightCtrl, roomsCtrl, bathCtrl, structCtrl, foundCtrl, roofCtrl, wallCtrl,
          floorTypeCtrl, estBudgetCtrl, matBudgetCtrl, labBudgetCtrl, eqpBudgetCtrl,
          trpBudgetCtrl, spentCtrl, docCtrl,
        ],
        child: StatefulBuilder(
          builder: (ctx, setDlg) => AlertDialog(
          title: Text(existing == null ? 'New Project' : 'Edit Project'),
          content: SizedBox(
            width: 360,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('A. Basic Information', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Project Name *', border: OutlineInputBorder())),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<ProjectClassification>(
                    initialValue: cls,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Classification', border: OutlineInputBorder()),
                    items: ProjectClassification.values
                        .map((c) => DropdownMenuItem(value: c, child: Text(c.label)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDlg(() => cls = v);
                    },
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<ProjectStatus>(
                    initialValue: status,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
                    items: ProjectStatus.values
                        .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        setDlg(() {
                          status = v;
                          progress = v.defaultProgress;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  Text('Progress: ${(progress * 100).toStringAsFixed(0)}%', style: const TextStyle(fontSize: 12)),
                  Slider(
                    value: progress.clamp(0, 1),
                    onChanged: (v) => setDlg(() => progress = v),
                  ),
                  TextField(controller: clientCtrl, decoration: const InputDecoration(labelText: 'Client Name', border: OutlineInputBorder())),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(child: TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Phone', border: OutlineInputBorder()))),
                    const SizedBox(width: 6),
                    Expanded(child: TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()))),
                  ]),
                  const SizedBox(height: 8),
                  TextField(controller: addrCtrl, decoration: const InputDecoration(labelText: 'Site Address', border: OutlineInputBorder())),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(child: TextField(controller: cityCtrl, decoration: const InputDecoration(labelText: 'City', border: OutlineInputBorder()))),
                    const SizedBox(width: 6),
                    Expanded(child: TextField(controller: stateCtrl, decoration: const InputDecoration(labelText: 'State', border: OutlineInputBorder()))),
                    const SizedBox(width: 6),
                    Expanded(child: TextField(controller: pinCtrl, decoration: const InputDecoration(labelText: 'PIN', border: OutlineInputBorder()))),
                  ]),
                  const SizedBox(height: 8),
                  TextField(controller: targetDateCtrl, decoration: const InputDecoration(labelText: 'Expected Completion (YYYY-MM-DD)', border: OutlineInputBorder())),
                  const SizedBox(height: 8),
                  TextField(controller: descCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Project Description', border: OutlineInputBorder())),
                  const SizedBox(height: 12),
                  const Text('B. Specifications', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  Row(children: [
                    Expanded(child: TextField(controller: plotCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Plot (sf)', border: OutlineInputBorder()))),
                    const SizedBox(width: 6),
                    Expanded(child: TextField(controller: builtCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Built-up (sf)', border: OutlineInputBorder()))),
                  ]),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(child: TextField(controller: carpetCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Carpet (sf)', border: OutlineInputBorder()))),
                    const SizedBox(width: 6),
                    Expanded(child: TextField(controller: plinthCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Plinth (sf)', border: OutlineInputBorder()))),
                  ]),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(child: TextField(controller: floorsCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Floors', border: OutlineInputBorder()))),
                    const SizedBox(width: 6),
                    Expanded(child: TextField(controller: heightCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Height (ft)', border: OutlineInputBorder()))),
                    const SizedBox(width: 6),
                    Expanded(child: TextField(controller: roomsCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Rooms', border: OutlineInputBorder()))),
                    const SizedBox(width: 6),
                    Expanded(child: TextField(controller: bathCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Baths', border: OutlineInputBorder()))),
                  ]),
                  const SizedBox(height: 8),
                  TextField(controller: structCtrl, decoration: const InputDecoration(labelText: 'Structural System', border: OutlineInputBorder())),
                  const SizedBox(height: 6),
                  TextField(controller: foundCtrl, decoration: const InputDecoration(labelText: 'Foundation Type', border: OutlineInputBorder())),
                  const SizedBox(height: 6),
                  TextField(controller: roofCtrl, decoration: const InputDecoration(labelText: 'Roof Type', border: OutlineInputBorder())),
                  const SizedBox(height: 6),
                  TextField(controller: wallCtrl, decoration: const InputDecoration(labelText: 'Wall Type', border: OutlineInputBorder())),
                  const SizedBox(height: 6),
                  TextField(controller: floorTypeCtrl, decoration: const InputDecoration(labelText: 'Flooring Type', border: OutlineInputBorder())),
                  const SizedBox(height: 12),
                  const Text('C. Financial Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  Row(children: [
                    Expanded(child: TextField(controller: estBudgetCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Est. Budget', border: OutlineInputBorder()))),
                    const SizedBox(width: 6),
                    Expanded(child: TextField(controller: spentCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Actual Spent', border: OutlineInputBorder()))),
                  ]),
                  const SizedBox(height: 6),
                  Row(children: [
                    Expanded(child: TextField(controller: matBudgetCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Material', border: OutlineInputBorder()))),
                    const SizedBox(width: 6),
                    Expanded(child: TextField(controller: labBudgetCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Labour', border: OutlineInputBorder()))),
                  ]),
                  const SizedBox(height: 6),
                  Row(children: [
                    Expanded(child: TextField(controller: eqpBudgetCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Equipment', border: OutlineInputBorder()))),
                    const SizedBox(width: 6),
                    Expanded(child: TextField(controller: trpBudgetCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Transport', border: OutlineInputBorder()))),
                  ]),
                  const SizedBox(height: 12),
                  const Text('D. Documentation References', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 4),
                  const Text(
                    'Log drawing, photo, quotation, or BOQ filenames here (native file attachment requires adding file-picker permissions in a future build).',
                    style: TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: docCtrl, decoration: const InputDecoration(labelText: 'Document / Drawing Ref', border: OutlineInputBorder()))),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () {
                          final v = docCtrl.text.trim();
                          if (v.isEmpty) return;
                          setDlg(() {
                            docs.add(ProjectDocumentRef(
                              id: '${DateTime.now().microsecondsSinceEpoch}',
                              name: v,
                              docType: 'Ref',
                              addedDateIso: DateTime.now().toIso8601String().split('T').first,
                            ));
                            docCtrl.clear();
                          });
                        },
                      ),
                    ],
                  ),
                  if (docs.isNotEmpty)
                    Wrap(
                      spacing: 4,
                      children: docs
                          .map((d) => Chip(
                                label: Text(d.name, style: const TextStyle(fontSize: 11)),
                                onDeleted: () => setDlg(() => docs.removeWhere((x) => x.id == d.id)),
                              ))
                          .toList(),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final title = nameCtrl.text.trim();
                if (title.isEmpty) return;
                Navigator.of(ctx).pop(
                  ProjectRecord(
                    id: existing?.id ?? 'PRJ-${DateTime.now().millisecondsSinceEpoch % 1000000}',
                    projectName: title,
                    classification: cls,
                    status: status,
                    clientName: clientCtrl.text.trim().isEmpty ? 'Client' : clientCtrl.text.trim(),
                    clientPhone: phoneCtrl.text.trim(),
                    clientEmail: emailCtrl.text.trim(),
                    siteAddress: addrCtrl.text.trim(),
                    city: cityCtrl.text.trim(),
                    state: stateCtrl.text.trim(),
                    pinCode: pinCtrl.text.trim(),
                    description: descCtrl.text.trim(),
                    createdDateIso: existing?.createdDateIso ?? DateTime.now().toIso8601String().split('T').first,
                    expectedCompletionIso: targetDateCtrl.text.trim(),
                    plotAreaSqFt: double.tryParse(plotCtrl.text) ?? 0,
                    builtUpAreaSqFt: double.tryParse(builtCtrl.text) ?? 0,
                    carpetAreaSqFt: double.tryParse(carpetCtrl.text) ?? 0,
                    plinthAreaSqFt: double.tryParse(plinthCtrl.text) ?? 0,
                    floors: int.tryParse(floorsCtrl.text) ?? 1,
                    buildingHeightFt: double.tryParse(heightCtrl.text) ?? 10,
                    rooms: int.tryParse(roomsCtrl.text) ?? 0,
                    bathrooms: int.tryParse(bathCtrl.text) ?? 0,
                    structuralSystem: structCtrl.text.trim(),
                    foundationType: foundCtrl.text.trim(),
                    roofType: roofCtrl.text.trim(),
                    wallType: wallCtrl.text.trim(),
                    flooringType: floorTypeCtrl.text.trim(),
                    estimatedBudget: double.tryParse(estBudgetCtrl.text) ?? 0,
                    materialBudget: double.tryParse(matBudgetCtrl.text) ?? 0,
                    labourBudget: double.tryParse(labBudgetCtrl.text) ?? 0,
                    equipmentBudget: double.tryParse(eqpBudgetCtrl.text) ?? 0,
                    transportBudget: double.tryParse(trpBudgetCtrl.text) ?? 0,
                    actualExpenditure: double.tryParse(spentCtrl.text) ?? 0,
                    progressPercent: progress,
                    archived: existing?.archived ?? false,
                    currency: existing?.currency ?? widget.state.settings.currency,
                    boqItems: existing?.boqItems ?? const [],
                    labourRecords: existing?.labourRecords ?? const [],
                    documents: docs,
                    contingencyPercent: existing?.contingencyPercent ?? widget.state.settings.defaultContingencyPercent,
                    gstPercent: existing?.gstPercent ?? widget.state.settings.defaultGstPercent,
                  ),
                );
              },
              child: const Text('Save Project'),
            ),
          ],
        ),
      ),
      ),
    );

    if (saved != null && mounted) {
      widget.state.upsertProject(saved);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved "${saved.projectName}" locally.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = _searchCtrl.text.trim().toLowerCase();
    final filtered = widget.state.projects.where((p) {
      if (widget.showArchivedOnly && !p.archived) return false;
      if (_classFilter != null && p.classification != _classFilter) return false;
      if (_statusFilter != null && p.status != _statusFilter) return false;
      if (q.isEmpty) return true;
      return p.projectName.toLowerCase().contains(q) ||
          p.clientName.toLowerCase().contains(q) ||
          p.city.toLowerCase().contains(q) ||
          p.id.toLowerCase().contains(q);
    }).toList();

    filtered.sort((a, b) => _newestFirst
        ? b.createdDateIso.compareTo(a.createdDateIso)
        : a.createdDateIso.compareTo(b.createdDateIso));

    final cur = widget.state.settings.currency;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchCtrl,
                decoration: const InputDecoration(
                  labelText: 'Search projects, ID, client, city',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              onPressed: () => _openEditor(null),
              icon: const Icon(Icons.add),
              label: const Text('New'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              FilterChip(
                label: Text(_newestFirst ? 'Newest ↓' : 'Oldest ↑'),
                selected: true,
                onSelected: (_) => setState(() => _newestFirst = !_newestFirst),
              ),
              const SizedBox(width: 6),
              ChoiceChip(
                label: const Text('All Status'),
                selected: _statusFilter == null,
                onSelected: (_) => setState(() => _statusFilter = null),
              ),
              ...ProjectStatus.values.map((s) => Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: ChoiceChip(
                      label: Text(s.label, style: const TextStyle(fontSize: 11.5)),
                      selected: _statusFilter == s,
                      onSelected: (_) => setState(() => _statusFilter = s),
                    ),
                  )),
            ],
          ),
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('All Types'),
                selected: _classFilter == null,
                onSelected: (_) => setState(() => _classFilter = null),
              ),
              ...ProjectClassification.values.map((c) => Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: ChoiceChip(
                      label: Text(c.label, style: const TextStyle(fontSize: 11.5)),
                      selected: _classFilter == c,
                      onSelected: (_) => setState(() => _classFilter = c),
                    ),
                  )),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (filtered.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Text('No matching projects yet.'),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => _openEditor(null),
                    icon: const Icon(Icons.create_new_folder_outlined),
                    label: const Text('Create First Project'),
                  ),
                ],
              ),
            ),
          )
        else
          ...filtered.map((p) {
            final variation = p.costVariation;
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            p.projectName,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                        Chip(
                          label: Text(p.status.label, style: const TextStyle(fontSize: 11)),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    Text(
                      '${p.id} · ${p.classification.label} · Client: ${p.clientName}${p.city.isNotEmpty ? " · ${p.city}" : ""}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: p.progressPercent.clamp(0, 1)),
                    const SizedBox(height: 6),
                    Text(
                      'Progress: ${(p.progressPercent * 100).toStringAsFixed(0)}% · Built-up: ${p.builtUpAreaSqFt.toStringAsFixed(0)} sf · Est: $cur${p.estimatedProjectCost.toStringAsFixed(0)} · Spent: $cur${p.actualExpenditure.toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    if (variation != 0)
                      Text(
                        'Cost Variation: ${variation > 0 ? "+" : ""}$cur${variation.toStringAsFixed(0)} · Remaining: $cur${p.remainingBudget.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: variation > 0 ? EstimateColors.amber : EstimateColors.emerald,
                        ),
                      ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _openEditor(p),
                          icon: const Icon(Icons.edit_outlined, size: 16),
                          label: const Text('Edit'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () {
                            widget.state.loadProjectIntoBoq(p);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Loaded "${p.projectName}" into BOQ.')),
                            );
                          },
                          icon: const Icon(Icons.receipt_long_outlined, size: 16),
                          label: const Text('Load BOQ'),
                        ),
                        IconButton(
                          tooltip: 'Duplicate project',
                          icon: const Icon(Icons.copy_outlined, size: 18),
                          onPressed: () => widget.state.duplicateProject(p),
                        ),
                        IconButton(
                          tooltip: p.archived ? 'Restore project' : 'Archive project',
                          icon: Icon(
                            p.archived ? Icons.unarchive_outlined : Icons.archive_outlined,
                            size: 18,
                          ),
                          onPressed: () => widget.state.upsertProject(p.copyWith(archived: !p.archived)),
                        ),
                        IconButton(
                          tooltip: 'Delete project',
                          icon: const Icon(Icons.delete_outline, size: 18),
                          onPressed: () => widget.state.deleteProject(p.id),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
