import 'package:core_ui/core_ui.dart';
import 'package:material_ui/material_ui.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: TextWidget.display(text: AppStrings.appName, size: 24),
      ),
    );
  }
}
