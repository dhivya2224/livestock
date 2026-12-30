import 'package:flutter/material.dart';

import 'core/navigation/app_router.dart';
import 'theme/app_theme.dart';

class LivestockHealthLogApp extends StatelessWidget {
  const LivestockHealthLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Livestock Health Log',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: appRouter,
    );
  }
}
