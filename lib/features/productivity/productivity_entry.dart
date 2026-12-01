import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'features/productivity/presentation/controllers/goals_controller.dart';
import 'features/productivity/presentation/controllers/productivity_controller.dart';
import 'features/productivity/presentation/screens/productivity_page_screen.dart';

class ProductivityEntry extends StatelessWidget {
  const ProductivityEntry({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProductivityController()),
        ChangeNotifierProvider(create: (_) => GoalsController()),
      ],
      child: Theme(
        data: AppTheme.darkTheme,
        child: ProductivityPageScreen(
          onGoBack: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }
}
