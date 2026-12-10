import 'package:flutter/material.dart';

import '../models/models.dart';
import '../design_system/design_system.dart';

Set<String> masteryOptions(String current) => {
  '未标注',
  '未掌握',
  '部分掌握',
  '已掌握',
  if (current.isNotEmpty) current,
};

class RequirementEdit {
  final String content, requirement;
  final double weight;
  const RequirementEdit(this.content, this.requirement, this.weight);
}

class RequirementDialog extends StatefulWidget {
  final SyllabusItemInfo? item;
  const RequirementDialog({super.key, this.item});
  @override
  State<RequirementDialog> createState() => _RequirementDialogState();
}

class _RequirementDialogState extends State<RequirementDialog> {
  late final _content = TextEditingController(text: widget.item?.content ?? '');
  late final _originalLevel = widget.item?.requirement ?? '未标注';
  late String _level = _originalLevel.isEmpty ? '未标注' : _originalLevel;
  late final _weight = TextEditingController(
    text: '${widget.item?.weight ?? 1}',
  );
  String? _error;
  @override
  void dispose() {
    _content.dispose();
    _weight.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StudyDialog(
    title: Text(widget.item == null ? '新增考点' : '编辑考点'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        StudyField(
          controller: _content,
          maxLines: 4,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: '考纲要求',
            hintText: '填写一条可独立命题的要求',
          ),
        ),
        DropdownButtonFormField<String>(
          initialValue: _level,
          isExpanded: true,
          decoration: const InputDecoration(labelText: '掌握程度'),
          items: [
            for (final level in masteryOptions(_originalLevel))
              DropdownMenuItem(
                value: level,
                child: Text(level, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (value) {
            if (value != null) _level = value;
          },
        ),
        StudyField(
          controller: _weight,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: '抽取权重',
            helperText: '同范围内相对权重；0 表示不抽取',
          ),
        ),
        if (_error != null) StudyNotice(text: _error!, tone: StudyTone.danger),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('取消'),
      ),
      StudyButton(
        label: '保存',
        onPressed: () {
          final weight = double.tryParse(_weight.text);
          if (_content.text.trim().isEmpty ||
              weight == null ||
              !weight.isFinite ||
              weight < 0) {
            setState(() => _error = '请填写具体要求及有效的非负权重');
            return;
          }
          Navigator.pop(
            context,
            RequirementEdit(_content.text.trim(), _level, weight),
          );
        },
      ),
    ],
  );
}
