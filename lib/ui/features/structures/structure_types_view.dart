import 'package:material_ui/material_ui.dart';
import '../../../domain/models/structure_types_data.dart';
import '../../core/estimate_theme.dart';

class StructureTypesView extends StatefulWidget {
  const StructureTypesView({super.key});

  @override
  State<StructureTypesView> createState() => _StructureTypesViewState();
}

class _StructureTypesViewState extends State<StructureTypesView> {
  StructureGroup? _group;
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showDetail(StructureTypeInfo s) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.name),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(s.group.label, style: const TextStyle(fontSize: 12, color: EstimateColors.goldPrimary)),
              const SizedBox(height: 8),
              _kv('Definition', s.definition),
              _kv('Characteristics', s.characteristics),
              _kv('Applications', s.applications),
              _kv('Materials', s.materials),
              _kv('Typical Stages', s.stages),
              _kv('Estimation Requirements', s.estimationReqs),
              _kv('Relevant Drawings', s.drawings),
              _kv('Advantages', s.advantages),
              _kv('Limitations', s.limitations),
              const Divider(),
              const Text(structureDisclaimer, style: TextStyle(fontSize: 11, color: EstimateColors.amber)),
            ],
          ),
        ),
        actions: [
          FilledButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Close')),
        ],
      ),
    );
  }

  Widget _kv(String label, String val) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: RichText(
          text: TextSpan(
            style: DefaultTextStyle.of(context).style.copyWith(fontSize: 12.5, height: 1.35),
            children: [
              TextSpan(text: '$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
              TextSpan(text: val),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final q = _searchCtrl.text.trim().toLowerCase();
    final filtered = allStructureTypes.where((s) {
      if (_group != null && s.group != _group) return false;
      if (q.isEmpty) return true;
      return s.name.toLowerCase().contains(q) ||
          s.definition.toLowerCase().contains(q) ||
          s.group.label.toLowerCase().contains(q);
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(structureDisclaimer, style: TextStyle(fontSize: 11.5, color: EstimateColors.amber)),
        const SizedBox(height: 8),
        TextField(
          controller: _searchCtrl,
          decoration: const InputDecoration(
            labelText: 'Search 59 structure types, foundations, roofs',
            prefixIcon: Icon(Icons.search),
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: Text('All (${allStructureTypes.length})'),
                selected: _group == null,
                onSelected: (_) => setState(() => _group = null),
              ),
              ...StructureGroup.values.map((g) => Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: ChoiceChip(
                      label: Text(g.label, style: const TextStyle(fontSize: 11.5)),
                      selected: _group == g,
                      onSelected: (_) => setState(() => _group = g),
                    ),
                  )),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ...filtered.map(
          (s) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('${s.group.label} · ${s.definition}', maxLines: 2, overflow: TextOverflow.ellipsis),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showDetail(s),
            ),
          ),
        ),
      ],
    );
  }
}
