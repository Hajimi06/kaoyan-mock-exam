import 'dart:ui' show PlatformDispatcher;

import 'src/ui/launch_quote.dart';
import 'src/design_system/spring_scene.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'src/data/database.dart';
import 'src/services/image_store.dart';
import 'src/services/app_log.dart';
import 'src/ui/workspace_screen.dart';
import 'src/design_system/design_system.dart';
import 'src/ui/providers.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase();
  AppLog.store = AppLogStore(db);
  final previousFlutterHandler = FlutterError.onError;
  FlutterError.onError = (details) {
    AppLog.record(
      AppLogEvent.frameworkError,
      level: AppLogLevel.error,
      error: details.exception,
      stack: details.stack,
    );
    previousFlutterHandler?.call(details);
  };
  final previousRuntimeHandler = PlatformDispatcher.instance.onError;
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLog.record(
      AppLogEvent.runtimeError,
      level: AppLogLevel.error,
      error: error,
      stack: stack,
    );
    return previousRuntimeHandler?.call(error, stack) ?? false;
  };
  final quote = await (() async {
    try {
      await ImageStore.init();
      await seedDefaultExam(db);
      return await loadLaunchQuote();
    } catch (error, stack) {
      AppLog.record(
        AppLogEvent.startupFailed,
        level: AppLogLevel.error,
        error: error,
        stack: stack,
      );
      rethrow;
    }
  })();
  AppLog.record(AppLogEvent.appStarted);
  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        launchQuoteProvider.overrideWithValue(quote),
      ],
      child: MyApp(phonePreview: args.contains('--phone-preview')),
    ),
  );
}

class MyApp extends StatelessWidget {
  final bool phonePreview;
  const MyApp({super.key, this.phonePreview = false});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '专业课模拟卷',
      debugShowCheckedModeBanner: false,
      theme: StudyTheme.light,
      darkTheme: StudyTheme.dark,
      themeMode: ThemeMode.light,
      builder: (context, child) {
        final scene = SpringScene(child: child ?? const SizedBox.shrink());
        if (!phonePreview) return scene;
        return ColoredBox(
          color: const Color(0xFF111914),
          child: Center(
            child: FittedBox(
              fit: BoxFit.contain,
              child: SizedBox(
                width: 390,
                height: 844,
                child: MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    size: const Size(390, 844),
                    padding: EdgeInsets.zero,
                    viewPadding: EdgeInsets.zero,
                    viewInsets: EdgeInsets.zero,
                  ),
                  child: scene,
                ),
              ),
            ),
          ),
        );
      },
      home: const WorkspaceScreen(),
    );
  }
}
