import 'package:flutter/material.dart';
import 'package:partidos14/app/app.dart';
import 'package:partidos14/app/di/app_dependencies.dart';

void main() {
  final dependencies = AppDependencies.create();
  runApp(MyApp(dependencies: dependencies));
}

class MyApp extends StatelessWidget {
  MyApp({
    super.key,
    AppDependencies? dependencies,
  }) : _dependencies = dependencies ?? AppDependencies.create();

  final AppDependencies _dependencies;

  @override
  Widget build(BuildContext context) {
    return PartidosApp(dependencies: _dependencies);
  }
}
