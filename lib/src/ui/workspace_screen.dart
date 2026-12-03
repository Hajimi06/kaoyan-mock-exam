import '../design_system/spring_scene.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design_system/design_system.dart';
import 'analysis_screen.dart';
import 'config_screen.dart';
import 'generated_screen.dart';
import 'home_screen.dart';
import 'knowledge_tree_screen.dart';
import 'paper_config_screen.dart';
import 'question_bank_screen.dart';
import 'settings_screen.dart';
import 'providers.dart';
import 'workspace_data.dart';
import 'workspace_navigation.dart';

class WorkspaceScreen extends ConsumerStatefulWidget {
  const WorkspaceScreen({super.key});
  @override
  ConsumerState<WorkspaceScreen> createState() => _WorkspaceScreenState();
}

class _WorkspaceScreenState extends ConsumerState<WorkspaceScreen> {
  var _navigator = GlobalKey<NavigatorState>();
  final _scaffold = GlobalKey<ScaffoldState>();
  WorkspaceSection _active = WorkspaceSection.overview;
  late _WorkspaceObserver _observer;
  late int _navigationExam;
  int _generation = 0;
  @override
  void initState() {
    super.initState();
    _navigationExam = ref.read(currentExamProvider);
    _observer = _createObserver();
  }

  _WorkspaceObserver _createObserver() {
    final generation = ++_generation;
    return _WorkspaceObserver(
      (section) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && generation == _generation && _active != section) {
            setState(() => _active = section);
          }
        });
      },
      () {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && generation == _generation) {
            ref.invalidate(workspaceDataProvider);
          }
        });
      },
    );
  }

  void _open(WorkspaceSection destination) {
    if (_observer.routes.isNotEmpty && _observer.routes.last is PopupRoute) {
      return;
    }
    final section = destination.needsExam && ref.read(currentExamProvider) <= 0
        ? WorkspaceSection.configs
        : destination;
    _scaffold.currentState?.closeDrawer();
    if (_active != section) {
      setState(() => _active = section);
    }
    if (section == WorkspaceSection.overview && _observer.routes.length == 1) {
      ref.invalidate(workspaceDataProvider);
    }
    if (_observer.routes.any((r) => r.settings.name == section.path)) {
      _navigator.currentState!.popUntil((r) => r.settings.name == section.path);
    } else {
      _navigator.currentState!.pushNamed(section.path);
    }
  }

  Widget _page(WorkspaceSection section) => switch (section) {
    WorkspaceSection.overview => const HomeScreen(),
    WorkspaceSection.knowledge => const KnowledgeTreeScreen(),
    WorkspaceSection.questions => const QuestionBankScreen(),
    WorkspaceSection.generate => const PaperConfigScreen(),
    WorkspaceSection.papers => const GeneratedScreen(),
    WorkspaceSection.analysis => const AnalysisScreen(),
    WorkspaceSection.configs => const ConfigScreen(),
    WorkspaceSection.settings => const SettingsScreen(),
  };
  @override
  Widget build(BuildContext context) {
    final name = ref.watch(currentExamNameProvider).value ?? '读取配置…';
    final examId = ref.watch(currentExamProvider);
    final selected = examId > 0;
    if (_navigationExam != examId) {
      _navigationExam = examId;
      _navigator = GlobalKey<NavigatorState>();
      _observer = _createObserver();
      _active = WorkspaceSection.overview;
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final expanded = constraints.maxWidth >= 1000;
        final drawer = constraints.maxWidth < 720;
        final navigation = _WorkspaceSidebar(
          expanded: true,
          active: _active,
          examName: selected ? name : '尚未选择配置',
          onOpen: _open,
        );
        return WorkspaceNavigation(
          open: _open,
          child: StudyChrome(
            onOpenMenu: drawer
                ? () => _scaffold.currentState?.openDrawer()
                : null,
            child: Scaffold(
              key: _scaffold,
              drawer: drawer
                  ? Drawer(
                      backgroundColor: const Color(0xFF244735),
                      child: navigation,
                    )
                  : null,
              body: SafeArea(
                child: Row(
                  children: [
                    if (!drawer)
                      SizedBox(
                        key: const ValueKey('workspace-sidebar'),
                        width: expanded ? StudySpace.sidebarWidth : 64,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(10, 12, 0, 12),
                          child: GlassSurface(
                            dark: true,
                            blur: true,
                            child: _WorkspaceSidebar(
                              expanded: expanded,
                              active: _active,
                              examName: selected ? name : '尚未选择配置',
                              onOpen: _open,
                            ),
                          ),
                        ),
                      ),
                    Expanded(
                      child: NavigatorPopHandler<Object?>(
                        onPopWithResult: (result) =>
                            _navigator.currentState?.pop(result),
                        child: Navigator(
                          key: _navigator,
                          observers: [_observer],
                          onGenerateRoute: (settings) {
                            final section = WorkspaceSection.values.firstWhere(
                              (s) => s.path == settings.name,
                              orElse: () => WorkspaceSection.overview,
                            );
                            return PageRouteBuilder<void>(
                              settings: settings,
                              transitionDuration:
                                  MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero
                                  : const Duration(milliseconds: 180),
                              reverseTransitionDuration:
                                  MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero
                                  : const Duration(milliseconds: 140),
                              transitionsBuilder: (_, animation, _, child) =>
                                  FadeTransition(
                                    opacity: animation.drive(
                                      CurveTween(curve: Curves.easeOut),
                                    ),
                                    child: child,
                                  ),
                              pageBuilder: (_, _, _) => _page(section),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WorkspaceObserver extends NavigatorObserver {
  final List<Route<dynamic>> routes = [];
  final ValueChanged<WorkspaceSection> onChanged;
  final VoidCallback onOverviewRevealed;
  _WorkspaceObserver(this.onChanged, this.onOverviewRevealed);
  void _update() {
    for (final route in routes.reversed) {
      for (final section in WorkspaceSection.values) {
        if (section.path == route.settings.name) {
          onChanged(section);
          return;
        }
      }
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    routes.add(route);
    _update();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    routes.remove(route);
    _update();
    if (previousRoute?.settings.name == WorkspaceSection.overview.path ||
        previousRoute?.settings.name == '/study-overview') {
      onOverviewRevealed();
    }
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    routes.remove(route);
    _update();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final index = oldRoute == null ? -1 : routes.indexOf(oldRoute);
    if (index >= 0 && newRoute != null) routes[index] = newRoute;
    _update();
  }
}

class _WorkspaceSidebar extends StatelessWidget {
  final bool expanded;
  final WorkspaceSection active;
  final String examName;
  final ValueChanged<WorkspaceSection> onOpen;
  const _WorkspaceSidebar({
    required this.expanded,
    required this.active,
    required this.examName,
    required this.onOpen,
  });
  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0x00183D2E),
    child: ListView(
      padding: EdgeInsets.symmetric(
        horizontal: expanded ? 12 : 8,
        vertical: 24,
      ),
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: expanded ? 8 : 0),
          child: Row(
            children: [
              const Icon(Icons.layers_outlined, color: Colors.white, size: 25),
              if (expanded) ...[
                const SizedBox(width: 10),
                const Text(
                  '研习',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        if (expanded) ...[
          InkWell(
            onTap: () => onOpen(WorkspaceSection.configs),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '当前配置',
                    style: TextStyle(fontSize: 11, color: Color(0xFFC3D2C0)),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    examName,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.7,
                      color: Color(0xFFE4EAF6),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
        for (final section in WorkspaceSection.values) ...[
          if (section == WorkspaceSection.configs)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(color: Color(0xFF304058)),
            ),
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Semantics(
              label: section.label,
              button: true,
              selected: active == section,
              onTap: () => onOpen(section),
              excludeSemantics: true,
              child: InkWell(
                key: ValueKey('nav-${section.name}'),
                onTap: () => onOpen(section),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 46),
                  padding: EdgeInsets.symmetric(
                    horizontal: expanded ? 12 : 0,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: active == section
                        ? const Color(0x447FAD88)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: expanded
                        ? MainAxisAlignment.start
                        : MainAxisAlignment.center,
                    children: [
                      Icon(
                        section.icon,
                        size: 19,
                        color: active == section
                            ? const Color(0xFFD1E8BF)
                            : const Color(0xFFC2D9C5),
                      ),
                      if (expanded) ...[
                        const SizedBox(width: 11),
                        Expanded(
                          child: Text(
                            section.label,
                            style: TextStyle(
                              fontSize: 13,
                              color: active == section
                                  ? Colors.white
                                  : const Color(0xFFC4CEE0),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
        if (expanded)
          const Padding(
            padding: EdgeInsets.fromLTRB(12, 23, 12, 0),
            child: Text(
              '本地学习空间',
              style: TextStyle(fontSize: 11, color: Color(0xFFC3D2C0)),
            ),
          ),
      ],
    ),
  );
}
