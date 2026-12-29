import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = AppStateController();
  await controller.init();

  runApp(
    ChangeNotifierProvider.value(
      value: controller,
      child: const AiAssistantUniverseApp(),
    ),
  );
}
