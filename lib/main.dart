import 'package:material_ui/material_ui.dart';
import 'ui/core/estimate_theme.dart';
import 'ui/features/home/views/estimate_home_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EstimateAiApp());
}

class EstimateAiApp extends StatelessWidget {
  const EstimateAiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ESTIMATE AI',
      debugShowCheckedModeBanner: false,
      theme: buildEstimateTheme(),
      home: const EstimateHomeView(),
    );
  }
}
