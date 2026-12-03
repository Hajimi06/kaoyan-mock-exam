import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../design_system/design_system.dart';

class RequirementPicker extends StatefulWidget {
  final List<RequirementInfo> requirements;
  const RequirementPicker({super.key, required this.requirements});
  @override
  State<RequirementPicker> createState() => _RequirementPickerState();
}

class _RequirementPickerState extends State<RequirementPicker> {
  String _query = '';
  @override
  Widget build(BuildContext context) => StudyDialog(
    title: const Text('关联考纲要求'),
    content: SizedBox(
      width: 560,
      height: math.min(480.0, MediaQuery.sizeOf(context).height * .6),
      child: Column(
        children: [
          TextField(
            decoration: const InputDecoration(labelText: '搜索路径或要求正文'),
            onChanged: (value) =>
                setState(() => _query = value.trim().toLowerCase()),
          ),
          Expanded(
            child: ListView(
              children: [
                for (final s in widget.requirements.where(
                  (s) =>
                      '${s.path} ${s.content}'.toLowerCase().contains(_query),
                ))
                  ListTile(
                    title: Text('[${s.requirement}] ${s.content}'),
                    subtitle: Text(
                      s.path.contains(' → ')
                          ? s.path.substring(0, s.path.lastIndexOf(' → '))
                          : s.moduleName,
                    ),
                    onTap: () => Navigator.pop(context, s.id),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('取消'),
      ),
    ],
  );
}
