import 'spring_scene.dart';

import 'package:flutter/material.dart';

import 'components.dart';
import 'tokens.dart';

class StudyChrome extends InheritedWidget {
  final VoidCallback? onOpenMenu;
  const StudyChrome({super.key, this.onOpenMenu, required super.child});
  static StudyChrome? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StudyChrome>();
  @override
  bool updateShouldNotify(StudyChrome oldWidget) =>
      oldWidget.onOpenMenu != onOpenMenu;
}

class StudyPage extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final Widget? bottomAction, aside;
  final List<Widget>? actions;
  final double maxWidth;
  const StudyPage({
    super.key,
    required this.title,
    required this.children,
    this.bottomAction,
    this.aside,
    this.actions,
    this.maxWidth = StudySpace.workspaceMax,
  });
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide =
          constraints.maxWidth >= StudySpace.asideBreakpoint &&
          maxWidth >= StudySpace.asideBreakpoint;
      return StudyScaffold(
        title: title,
        actions: actions,
        bottomAction: bottomAction,
        maxWidth: maxWidth,
        aside: wide ? aside : null,
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            ...children,
            if (!wide && aside != null) ...[const SizedBox(height: 24), aside!],
          ],
        ),
      );
    },
  );
}

class StudyScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final PreferredSizeWidget? tabs;
  final Widget? bottomAction, aside;
  final double maxWidth;
  const StudyScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.tabs,
    this.bottomAction,
    this.aside,
    this.maxWidth = StudySpace.workspaceMax,
  });
  @override
  Widget build(BuildContext context) {
    final openMenu = StudyChrome.maybeOf(context)?.onOpenMenu;
    final canPop = Navigator.of(context).canPop();
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        flexibleSpace: const GlassSurface(
          opacity: .45,
          blur: true,
          child: SizedBox.expand(),
        ),
        toolbarHeight: 68,
        leading: !canPop && openMenu != null
            ? IconButton(
                tooltip: '导航菜单',
                onPressed: openMenu,
                icon: const Icon(Icons.menu),
              )
            : null,
        actions: [
          if (canPop && openMenu != null)
            IconButton(
              tooltip: '导航菜单',
              onPressed: openMenu,
              icon: const Icon(Icons.menu),
            ),
          ...?actions,
        ],
        bottom: tabs,
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
              child: Material(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
                clipBehavior: Clip.antiAlias,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Expanded(child: body),
                          if (bottomAction != null)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                20,
                                12,
                                20,
                                16,
                              ),
                              child: SizedBox(
                                width: double.infinity,
                                child: bottomAction,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (aside != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 20, 20, 20),
                        child: SizedBox(
                          width: StudySpace.progressWidth,
                          child: SingleChildScrollView(child: aside!),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class StudyPanel extends StatelessWidget {
  final Widget child;
  const StudyPanel({super.key, required this.child});
  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: SizedBox(width: double.infinity, child: child),
    ),
  );
}

class StudyHeader extends StatelessWidget {
  final String eyebrow, title, description;
  const StudyHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.description,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          description,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}

class StudyActionCard extends StatelessWidget {
  final IconData icon;
  final String title, description;
  final VoidCallback? onTap;
  final Widget? trailing;
  const StudyActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.onTap,
    this.trailing,
  });
  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Theme.of(context).colorScheme.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null)
              trailing!
            else if (onTap != null)
              const Icon(Icons.arrow_forward_rounded, size: 20),
          ],
        ),
      ),
    ),
  );
}

class StudyStateView extends StatelessWidget {
  final String title, description;
  final IconData icon;
  final bool loading;
  final Widget? action;
  const StudyStateView({
    super.key,
    required this.title,
    this.description = '',
    this.icon = Icons.inbox_outlined,
    this.loading = false,
    this.action,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (loading)
          const CircularProgressIndicator()
        else
          Icon(icon, size: 36, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 16),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        if (description.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        if (action != null) ...[const SizedBox(height: 20), action!],
      ],
    ),
  );
}

class StudyField extends StatelessWidget {
  final TextEditingController? controller;
  final InputDecoration decoration;
  final TextInputType? keyboardType;
  final bool obscureText, autofocus, enabled;
  final int? maxLines;
  final ValueChanged<String>? onChanged;
  const StudyField({
    super.key,
    this.controller,
    this.decoration = const InputDecoration(),
    this.keyboardType,
    this.obscureText = false,
    this.autofocus = false,
    this.enabled = true,
    this.maxLines = 1,
    this.onChanged,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextField(
      controller: controller,
      decoration: decoration,
      keyboardType: keyboardType,
      obscureText: obscureText,
      autofocus: autofocus,
      enabled: enabled,
      maxLines: maxLines,
      onChanged: onChanged,
    ),
  );
}

class StudyStatus extends StatelessWidget {
  final String label;
  final StudyTone tone;
  const StudyStatus({
    super.key,
    required this.label,
    this.tone = StudyTone.neutral,
  });
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = StudyColors.of(context);
    final color = switch (tone) {
      StudyTone.success => colors.success,
      StudyTone.warning => colors.warning,
      StudyTone.danger => scheme.error,
      StudyTone.info => scheme.primary,
      _ => scheme.onSurfaceVariant,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: color.withValues(alpha: .4)),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: TextStyle(fontSize: 12, color: color)),
    );
  }
}

class AccuracyRow extends StatelessWidget {
  final String name;
  final int correct, total;
  const AccuracyRow({
    super.key,
    required this.name,
    required this.correct,
    required this.total,
  });
  @override
  Widget build(BuildContext context) => StudyPanel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(name, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              total == 0
                  ? '暂无记录'
                  : '$correct/$total 次 · ${(correct / total * 100).round()}%',
            ),
            if (total > 0 && correct / total < .6)
              const StudyStatus(label: '优先复习', tone: StudyTone.warning),
          ],
        ),
        if (total > 0) ...[
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: (correct / total).clamp(0, 1),
            minHeight: 6,
          ),
        ],
      ],
    ),
  );
}

class StudyFormField extends StatelessWidget {
  final String? initialValue;
  final ValueChanged<String>? onChanged;
  final InputDecoration decoration;
  final int? maxLines;
  const StudyFormField({
    super.key,
    this.initialValue,
    this.onChanged,
    this.decoration = const InputDecoration(),
    this.maxLines = 1,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      initialValue: initialValue,
      onChanged: onChanged,
      decoration: decoration,
      maxLines: maxLines,
    ),
  );
}

class StudyDialog extends AlertDialog {
  const StudyDialog({super.key, super.title, super.content, super.actions})
    : super(scrollable: true);
}

class StudyMetric extends StatelessWidget {
  final String label, value;
  const StudyMetric({super.key, required this.label, required this.value});
  @override
  Widget build(BuildContext context) => StudyPanel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontSize: 25),
        ),
      ],
    ),
  );
}

class StudySummaryLine extends StatelessWidget {
  final String label, value;
  const StudySummaryLine({super.key, required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          textAlign: TextAlign.end,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    ),
  );
}
