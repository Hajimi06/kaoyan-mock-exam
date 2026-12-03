import 'package:flutter/material.dart';

import 'tokens.dart';

enum StudyTone { neutral, info, success, warning, danger }

enum AnswerResult { none, correct, wrong, neutral }

class StudyButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  const StudyButton({
    super.key,
    required this.label,
    this.onPressed,
    this.busy = false,
  });
  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: busy ? null : onPressed,
    child: Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        if (busy)
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        Text(label),
      ],
    ),
  );
}

class StudySection extends StatelessWidget {
  final String title;
  final Widget child;
  const StudySection({super.key, required this.title, required this.child});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        child,
      ],
    ),
  );
}

class StudyNotice extends StatelessWidget {
  final String text;
  final StudyTone tone;
  const StudyNotice({
    super.key,
    required this.text,
    this.tone = StudyTone.info,
  });
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = StudyColors.of(context);
    final (foreground, background, icon) = switch (tone) {
      StudyTone.success => (
        colors.success,
        colors.successSurface,
        Icons.check_circle_outline,
      ),
      StudyTone.warning => (
        colors.warning,
        colors.warningSurface,
        Icons.warning_amber,
      ),
      StudyTone.danger => (
        scheme.error,
        scheme.errorContainer,
        Icons.error_outline,
      ),
      _ => (scheme.primary, scheme.primaryContainer, Icons.info_outline),
    };
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: foreground),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: TextStyle(color: foreground)),
          ),
        ],
      ),
    );
  }
}

class AnswerOption extends StatelessWidget {
  final String letter, text;
  final bool selected;
  final AnswerResult result;
  final VoidCallback? onSelect;
  const AnswerOption({
    super.key,
    required this.letter,
    required this.text,
    required this.selected,
    this.result = AnswerResult.none,
    this.onSelect,
  });
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = StudyColors.of(context);
    final color = switch (result) {
      AnswerResult.correct => colors.success,
      AnswerResult.wrong => scheme.error,
      _ => selected ? scheme.primary : scheme.onSurfaceVariant,
    };
    final background = switch (result) {
      AnswerResult.correct => colors.successSurface,
      AnswerResult.wrong => scheme.errorContainer,
      _ => selected ? scheme.primaryContainer : scheme.surface,
    };
    final feedback = result == AnswerResult.correct
        ? '正确答案'
        : result == AnswerResult.wrong
        ? '回答错误'
        : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(
              color:
                  !selected &&
                      (result == AnswerResult.none ||
                          result == AnswerResult.neutral)
                  ? scheme.outlineVariant
                  : color,
              width: selected ? 2 : 1,
            ),
          ),
          child: InkWell(
            onTap: onSelect,
            borderRadius: BorderRadius.circular(8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      letter,
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(text),
                          if (feedback != null)
                            Text(
                              feedback,
                              style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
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
