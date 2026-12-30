import 'package:material_ui/material_ui.dart';
import '../../../domain/models/project_models.dart';
import '../../core/app_state.dart';
import '../../core/dialog_helpers.dart';
import '../../core/estimate_theme.dart';

class NotesView extends StatefulWidget {
  const NotesView({super.key, required this.state});

  final EstimateAppState state;

  @override
  State<NotesView> createState() => _NotesViewState();
}

class _NotesViewState extends State<NotesView> {
  final _searchCtrl = TextEditingController();
  NoteCategory? _catFilter;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openEditor(ProjectNote? existing) async {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final bodyCtrl = TextEditingController(text: existing?.body ?? '');
    final attachCtrl = TextEditingController(text: existing?.attachmentLabel ?? '');
    final checkCtrl = TextEditingController();
    var cat = existing?.category ?? NoteCategory.siteInspection;
    var pinned = existing?.pinned ?? false;
    var projId = existing?.projectId;
    final checklist = List<NoteChecklistItem>.from(existing?.checklist ?? const []);

    final saved = await showDialog<ProjectNote>(
      context: context,
      builder: (ctx) => DialogControllerScope(
        controllers: [titleCtrl, bodyCtrl, attachCtrl, checkCtrl],
        child: StatefulBuilder(
          builder: (ctx, setDlg) => AlertDialog(
          title: Text(existing == null ? 'New Project Note' : 'Edit Note'),
          content: SizedBox(
            width: 340,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title *', border: OutlineInputBorder())),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<NoteCategory>(
                    initialValue: cat,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                    items: NoteCategory.values
                        .map((c) => DropdownMenuItem(value: c, child: Text(c.label)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDlg(() => cat = v);
                    },
                  ),
                  const SizedBox(height: 8),
                  if (widget.state.projects.isNotEmpty)
                    DropdownButtonFormField<String?>(
                      initialValue: widget.state.projects.any((p) => p.id == projId) ? projId : null,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Link Project', border: OutlineInputBorder()),
                      items: [
                        const DropdownMenuItem(value: null, child: Text('Unlinked')),
                        ...widget.state.projects.map(
                          (p) => DropdownMenuItem(value: p.id, child: Text(p.projectName)),
                        ),
                      ],
                      onChanged: (v) => setDlg(() => projId = v),
                    ),
                  const SizedBox(height: 8),
                  TextField(controller: bodyCtrl, maxLines: 4, decoration: const InputDecoration(labelText: 'Notes / Observations', border: OutlineInputBorder())),
                  const SizedBox(height: 8),
                  TextField(controller: attachCtrl, decoration: const InputDecoration(labelText: 'Photo / Document Reference', border: OutlineInputBorder())),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Pin important note'),
                    value: pinned,
                    onChanged: (v) => setDlg(() => pinned = v ?? false),
                  ),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: checkCtrl, decoration: const InputDecoration(labelText: 'Add checklist task'))),
                      IconButton(
                        icon: const Icon(Icons.add_task),
                        onPressed: () {
                          if (checkCtrl.text.trim().isEmpty) return;
                          setDlg(() {
                            checklist.add(NoteChecklistItem(text: checkCtrl.text.trim()));
                            checkCtrl.clear();
                          });
                        },
                      ),
                    ],
                  ),
                  ...checklist.asMap().entries.map(
                        (e) => CheckboxListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          value: e.value.done,
                          title: Text(e.value.text, style: const TextStyle(fontSize: 12)),
                          onChanged: (v) => setDlg(() => checklist[e.key] = e.value.copyWith(done: v ?? false)),
                        ),
                      ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty) return;
                Navigator.of(ctx).pop(
                  ProjectNote(
                    id: existing?.id ?? 'note_${DateTime.now().microsecondsSinceEpoch}',
                    title: titleCtrl.text.trim(),
                    body: bodyCtrl.text.trim(),
                    category: cat,
                    dateIso: existing?.dateIso ?? DateTime.now().toIso8601String().split('T').first,
                    pinned: pinned,
                    projectId: projId,
                    attachmentLabel: attachCtrl.text.trim(),
                    checklist: checklist,
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
      ),
    );

    if (saved != null && mounted) {
      widget.state.upsertNote(saved);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Note saved (${widget.state.lastSavedLabel}).')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = _searchCtrl.text.trim().toLowerCase();
    final filtered = widget.state.notes.where((n) {
      if (_catFilter != null && n.category != _catFilter) return false;
      if (q.isEmpty) return true;
      return n.title.toLowerCase().contains(q) ||
          n.body.toLowerCase().contains(q) ||
          n.category.label.toLowerCase().contains(q);
    }).toList();
    filtered.sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      return b.dateIso.compareTo(a.dateIso);
    });

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchCtrl,
                decoration: const InputDecoration(
                  labelText: 'Search project notes',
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
              label: const Text('Add'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Auto-save: ${widget.state.lastSavedLabel}', style: const TextStyle(fontSize: 11.5, color: Colors.grey)),
            TextButton.icon(
              onPressed: () async {
                final ok = await widget.state.saveNow();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(ok ? 'Notes saved locally.' : 'Save warning — check diagnostics.')),
                  );
                }
              },
              icon: const Icon(Icons.save_outlined, size: 16),
              label: const Text('Save Now'),
            ),
          ],
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('All'),
                selected: _catFilter == null,
                onSelected: (_) => setState(() => _catFilter = null),
              ),
              ...NoteCategory.values.map((c) => Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: ChoiceChip(
                      label: Text(c.label, style: const TextStyle(fontSize: 11.5)),
                      selected: _catFilter == c,
                      onSelected: (_) => setState(() => _catFilter = c),
                    ),
                  )),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (filtered.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('No notes recorded yet. Tap Add to create site inspection notes, checklists, or daily progress logs.'),
            ),
          )
        else
          ...filtered.map(
            (n) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (n.pinned)
                          const Padding(
                            padding: EdgeInsets.only(right: 6),
                            child: Icon(Icons.push_pin, size: 16, color: EstimateColors.goldPrimary),
                          ),
                        Expanded(
                          child: Text(n.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                        ),
                        IconButton(
                          icon: Icon(n.pinned ? Icons.push_pin : Icons.push_pin_outlined, size: 18),
                          onPressed: () => widget.state.upsertNote(n.copyWith(pinned: !n.pinned)),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          onPressed: () => _openEditor(n),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 18),
                          onPressed: () => widget.state.deleteNote(n.id),
                        ),
                      ],
                    ),
                    Text('${n.category.label} · ${n.dateIso}', style: const TextStyle(fontSize: 11.5, color: Colors.grey)),
                    if (n.body.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(n.body, style: const TextStyle(fontSize: 13)),
                    ],
                    if (n.attachmentLabel.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text('Attachment ref: ${n.attachmentLabel}', style: const TextStyle(fontSize: 11.5, color: EstimateColors.goldLight)),
                    ],
                    ...n.checklist.asMap().entries.map(
                          (e) => CheckboxListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            value: e.value.done,
                            title: Text(e.value.text, style: const TextStyle(fontSize: 12.5)),
                            onChanged: (v) {
                              final next = List<NoteChecklistItem>.from(n.checklist);
                              next[e.key] = e.value.copyWith(done: v ?? false);
                              widget.state.upsertNote(n.copyWith(checklist: next));
                            },
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
