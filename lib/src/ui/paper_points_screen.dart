import 'package:flutter/material.dart';

import '../design_system/design_system.dart';
import '../models/models.dart';

class PaperPointsScreen extends StatefulWidget {
  final String title;
  final List<QuestionData> questions;
  final Future<void> Function(Map<int, int>) onSave;

  const PaperPointsScreen({
    super.key,
    required this.title,
    required this.questions,
    required this.onSave,
  });

  @override
  State<PaperPointsScreen> createState() => _PaperPointsScreenState();
}

class _PaperPointsScreenState extends State<PaperPointsScreen> {
  final _edited = <int, String>{};
  bool _saving = false;
  String? _error;

  Future<void> _save() async {
    if (_saving) return;
    final points = <int, int>{};
    for (final entry in _edited.entries) {
      final value = int.tryParse(entry.value.trim());
      if (!validQuestionPoints(value)) {
        setState(() => _error = '每题分值须为 1–1000 的整数');
        return;
      }
      points[entry.key] = value!;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(points);
      if (mounted) {
        setState(() => _saving = false);
        await WidgetsBinding.instance.endOfFrame;
        if (mounted && ModalRoute.of(context)?.isCurrent == true) {
          Navigator.pop(context, true);
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = '分值保存失败，请重试';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: StudyPage(
      title: '设置解答题分值',
      bottomAction: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error case final String error)
            StudyNotice(text: error, tone: StudyTone.warning),
          StudyButton(
            label: '保存分值',
            busy: _saving,
            onPressed: _edited.isEmpty || _saving ? null : _save,
          ),
        ],
      ),
      children: [
        Text(widget.title),
        for (final (index, question) in widget.questions.indexed)
          if (question.type == kQuestionTypeAnswer)
            StudySection(
              title: '第 ${index + 1} 题',
              child: StudyPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(question.stem),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: 160,
                      child: TextFormField(
                        initialValue: '${question.points}',
                        enabled: !_saving,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: '满分'),
                        onChanged: (value) => setState(() {
                          _edited[question.id!] = value;
                          _error = null;
                        }),
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ],
    ),
  );
}
