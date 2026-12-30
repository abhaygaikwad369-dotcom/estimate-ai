import 'package:material_ui/material_ui.dart';

/// Disposes dialog TextEditingControllers strictly inside State.dispose(),
/// after Navigator's dialog fade-out animation finishes (prevents
/// "TextEditingController was used after being disposed" crashes).
class DialogControllerScope extends StatefulWidget {
  const DialogControllerScope({
    super.key,
    required this.controllers,
    required this.child,
  });

  final List<TextEditingController> controllers;
  final Widget child;

  @override
  State<DialogControllerScope> createState() => _DialogControllerScopeState();
}

class _DialogControllerScopeState extends State<DialogControllerScope> {
  @override
  void dispose() {
    for (final c in widget.controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
