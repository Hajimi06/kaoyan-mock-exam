import 'package:flutter/material.dart';

import '../design_system/design_system.dart';

class MaterialPreviewScreen extends StatelessWidget {
  final String title;
  final String text;
  late final List<String> _segments = [
    for (final paragraph in text.split(RegExp(r'\n\s*\n')))
      for (var offset = 0; offset < paragraph.length; offset += 1000)
        paragraph.substring(offset, (offset + 1000).clamp(0, paragraph.length)),
  ];
  MaterialPreviewScreen({super.key, required this.title, required this.text});

  @override
  Widget build(BuildContext context) => StudyScaffold(
    title: title,
    maxWidth: StudySpace.readingMax,
    body: ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _segments.length + 1,
      itemBuilder: (context, index) => index == 0
          ? Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: StudyNotice(
                text: '解析正文 · ${text.length} 字符。以下展示用于出题检索的文字，不保留 Word 原版排版。',
              ),
            )
          : Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: SelectableText(
                _segments[index - 1],
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
    ),
  );
}
