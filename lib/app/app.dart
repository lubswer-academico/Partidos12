import 'package:flutter/material.dart';
import 'package:partidos14/app/di/app_dependencies.dart';
import 'package:partidos14/app/theme/app_theme.dart';
import 'package:partidos14/features/matches/presentation/pages/matches_page.dart';

/// Widget raíz de la aplicación.
class PartidosApp extends StatelessWidget {
  const PartidosApp({
    super.key,
    required this.dependencies,
  });

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Partidos14',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: MatchesPage(
        getMatchesByDateUseCase: dependencies.getMatchesByDateUseCase,
        getMatchDetailByIdUseCase: dependencies.getMatchDetailByIdUseCase,
      ),
    );
  }
}
