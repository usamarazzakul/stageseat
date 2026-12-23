import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../presentation/event/event_screen.dart';
import 'theme/stage_theme.dart';

/// Root StageSeat application widget (dark-only Arena After Dark v1).
final class StageSeatApp extends StatelessWidget {
  const StageSeatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: buildStageTheme(),
      theme: buildStageTheme(),
      themeAnimationStyle: AnimationStyle.noAnimation,
      home: const EventScreen(),
    );
  }
}
