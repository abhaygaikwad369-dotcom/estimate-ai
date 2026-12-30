import 'package:material_ui/material_ui.dart';
import '../../../domain/models/ai_assistant_engine.dart';
import '../../../domain/models/estimate_models.dart';
import '../../core/app_state.dart';
import '../../core/estimate_theme.dart';

class AiAssistantView extends StatefulWidget {
  const AiAssistantView({super.key, required this.state});

  final EstimateAppState state;

  @override
  State<AiAssistantView> createState() => _AiAssistantViewState();
}

class _AiAssistantViewState extends State<AiAssistantView> {
  final _promptCtrl = TextEditingController(text: 'Estimate 1200 sq ft residential G+1 house');
  final _areaHintCtrl = TextEditingController();
  AiAssistantReply? _reply;

  static const _samples = [
    'Estimate 1200 sq ft residential G+1 house',
    'How many bricks for 10x10 wall?',
    'M20 concrete slab materials for 1000 sq ft',
    'Estimate 180 sq ft modular kitchen interior',
  ];

  @override
  void dispose() {
    _promptCtrl.dispose();
    _areaHintCtrl.dispose();
    super.dispose();
  }

  void _run([String? preset]) {
    if (preset != null) _promptCtrl.text = preset;
    final txt = _promptCtrl.text.trim();
    if (txt.isEmpty) return;
    setState(() {
      _reply = runOfflineEstimationAssistant(
        prompt: txt,
        currency: widget.state.settings.currency,
        imageAreaHintSqFt: double.tryParse(_areaHintCtrl.text.trim()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Row(
                  children: [
                    Icon(Icons.auto_awesome, color: EstimateColors.emerald, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'AI Estimation Assistant (Offline Engine)',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Honest status: Live cloud LLM / Vision image API is not configured in this standalone APK. This built-in engineering assistant parses your text locally, explains formulas, separates known facts from assumptions, and generates editable BOQ items.',
                  style: TextStyle(fontSize: 12, color: EstimateColors.amber),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _promptCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Describe project, wall, slab, or interior',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _areaHintCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Optional measured / photo-approx area (sq ft)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: _samples
                      .map((s) => ActionChip(
                            label: Text(s, style: const TextStyle(fontSize: 11)),
                            onPressed: () => _run(s),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: _run,
                  icon: const Icon(Icons.calculate_outlined),
                  label: const Text('Analyze & Generate Estimate'),
                ),
              ],
            ),
          ),
        ),
        if (_reply != null) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(_reply!.summary, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  const Divider(),
                  if (_reply!.knownInputs.isNotEmpty) ...[
                    const Text('Known Measurements / Inputs:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: EstimateColors.emerald)),
                    ..._reply!.knownInputs.map((e) => Text('• $e', style: const TextStyle(fontSize: 12))),
                    const SizedBox(height: 6),
                  ],
                  const Text('Assumptions & Approximations:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: EstimateColors.amber)),
                  ..._reply!.assumptions.map((e) => Text('• $e', style: const TextStyle(fontSize: 12))),
                  const SizedBox(height: 6),
                  const Text('Missing Information Needed:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                  ..._reply!.missingInfo.map((e) => Text('• $e', style: const TextStyle(fontSize: 12))),
                  const SizedBox(height: 6),
                  const Text('Formula & Steps:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                  Text(_reply!.formulaExplanation, style: const TextStyle(fontSize: 11.5, fontFamily: 'monospace')),
                  if (_reply!.suggestedBoqItems.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    FilledButton.tonalIcon(
                      onPressed: () {
                        for (final s in _reply!.suggestedBoqItems) {
                          widget.state.addBoqItem(EstimateLineItem(
                            id: '${DateTime.now().microsecondsSinceEpoch}_${s.trade.name}',
                            title: s.title,
                            trade: s.trade,
                            quantity: s.quantity,
                            unit: s.trade.defaultUnit,
                            unitRate: s.trade.defaultRateInr,
                            wastagePercent: s.wastagePercent,
                          ));
                        }
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Added ${_reply!.suggestedBoqItems.length} suggested item(s) to BOQ.')),
                        );
                      },
                      icon: const Icon(Icons.playlist_add),
                      label: Text('Add ${_reply!.suggestedBoqItems.length} Suggested Item(s) to BOQ'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
