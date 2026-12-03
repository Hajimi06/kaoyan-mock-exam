import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design_system/design_system.dart';
import '../design_system/spring_scene.dart';
import 'home_screen.dart' show StudyOverviewScreen;
import 'providers.dart';
import 'workspace_data.dart';
import 'workspace_navigation.dart';
import 'launch_quote.dart';
import 'config_screen.dart';
import 'paper_config_screen.dart';
import 'generated_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  void _open(BuildContext context, WorkspaceSection section) {
    final nav = WorkspaceNavigation.maybeOf(context);
    if (nav != null) {
      nav.open(section);
      return;
    }
    final Widget page = switch (section) {
      WorkspaceSection.generate => const PaperConfigScreen(),
      WorkspaceSection.papers => const GeneratedScreen(),
      WorkspaceSection.settings => const SettingsScreen(),
      _ => const ConfigScreen(),
    };
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(currentExamProvider) > 0;
    final name = ref.watch(currentExamNameProvider).value ?? '正在读取配置';
    ref.watch(workspaceDataProvider);
    final quote = launchQuotes[ref.watch(launchQuoteProvider)];
    final menu = StudyChrome.maybeOf(context)?.onOpenMenu;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, size) {
            final compact = size.maxWidth < 600;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      if (menu != null)
                        IconButton(
                          tooltip: '导航菜单',
                          onPressed: menu,
                          icon: const Icon(Icons.menu, color: Colors.white),
                        ),
                      if (compact &&
                          MediaQuery.textScalerOf(context).scale(20) < 30)
                        const Text(
                          '研习',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            shadows: [
                              Shadow(color: Colors.black54, blurRadius: 10),
                            ],
                          ),
                        ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            settings: const RouteSettings(
                              name: '/study-overview',
                            ),
                            builder: (_) => const StudyOverviewScreen(),
                          ),
                        ),
                        child: const Text(
                          '学习概览',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      IconButton(
                        tooltip: '全局设置',
                        onPressed: () =>
                            _open(context, WorkspaceSection.settings),
                        icon: const Icon(Icons.tune, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, area) => SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: area.maxHeight),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            SizedBox(
                              height: compact
                                  ? area.maxHeight * .40
                                  : area.maxHeight * .47,
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: compact ? 24 : 48,
                              ),
                              child: Text(
                                quote.$1,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: const Color(0xFFF4F1DA),
                                  fontSize: compact ? 21 : 28,
                                  height: 1.7,
                                  fontWeight: FontWeight.w500,
                                  shadows: const [
                                    Shadow(color: Colors.black, blurRadius: 14),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '— ${quote.$2}',
                              style: const TextStyle(
                                color: Color(0xFFDEDCCB),
                                fontSize: 12,
                                shadows: [
                                  Shadow(color: Colors.black, blurRadius: 8),
                                ],
                              ),
                            ),
                            const SizedBox(height: 26),
                            Container(
                              constraints: const BoxConstraints(maxWidth: 540),
                              margin: EdgeInsets.fromLTRB(
                                20,
                                0,
                                20,
                                compact ? 24 : 34,
                              ),
                              child: GlassSurface(
                                opacity: .36,
                                blur: true,
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        selected ? name : '从一份备考配置开始',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                          shadows: [
                                            Shadow(
                                              color: Colors.black54,
                                              blurRadius: 6,
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Wrap(
                                        spacing: 12,
                                        runSpacing: 8,
                                        alignment: WrapAlignment.center,
                                        children: [
                                          StudyButton(
                                            label: selected ? '生成模拟卷' : '选择配置',
                                            onPressed: () => _open(
                                              context,
                                              selected
                                                  ? WorkspaceSection.generate
                                                  : WorkspaceSection.configs,
                                            ),
                                          ),
                                          if (selected)
                                            TextButton(
                                              onPressed: () => _open(
                                                context,
                                                WorkspaceSection.papers,
                                              ),
                                              child: const Text(
                                                '我的试卷',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
