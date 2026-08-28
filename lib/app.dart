import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/theme/app_theme.dart';
import 'features/onboarding/screens/welcome_screen.dart';

class DishlyApp extends StatelessWidget {
  const DishlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayStyle,
      child: MaterialApp(
        title: 'Dishly AI',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(),
        home: const WelcomeScreen(),
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          minScaleFactor: 0.9,
          maxScaleFactor: 1.25,
          child: child!,
        ),
      ),
    );
  }
}
