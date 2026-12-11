import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../design_system/design_system.dart';

class SyllabusImportGuide extends StatelessWidget {
  const SyllabusImportGuide({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const SyllabusImportGuide()));

  static const _fixedExample = '''模块一：数据结构
章节一：树与二叉树
- 根据二叉树写出先序遍历序列
- 根据先序和中序序列还原二叉树''';

  static const _jsonExample = '''{
  "modules": [
    {
      "name": "数据结构",
      "chapters": [
        {
          "name": "树与二叉树",
          "knowledge_points": [
            {
              "name": "二叉树遍历",
              "syllabus": [
                {
                  "requirement": "未标注",
                  "content": "根据二叉树写出先序遍历序列"
                }
              ]
            }
          ]
        }
      ]
    }
  ]
}''';

  static const _modelExample = '''数据结构：树与二叉树
掌握二叉树的先序、中序、后序遍历，理解如何根据先序和中序序列还原二叉树。''';

  @override
  Widget build(BuildContext context) => const StudyPage(
    title: '大纲导入教程',
    maxWidth: 720,
    children: [
      Text('可以粘贴内容，也可以选择 UTF-8 文件。JSON 方式使用 .json，其余两种方式使用 .txt。'),
      SizedBox(height: 20),
      _GuideSection(
        title: '固定格式文本',
        instructions:
            '无需配置模型。按示例写模块和章节标题，每个考点单独一行，以「- 」开头。'
            '同一章节可以有多条考点。回到导入窗口，选择「固定格式文本」，粘贴后点击「导入」。',
        example: _fixedExample,
      ),
      _GuideSection(
        title: 'JSON',
        instructions:
            '无需配置模型。按示例填写模块、章节、考点和考纲要求，每条要求的正文单独写在 content 中。'
            '回到导入窗口，选择「JSON」，粘贴完整内容后点击「导入」。',
        example: _jsonExample,
      ),
      _GuideSection(
        title: '大模型识别',
        instructions:
            '在「全局设置」中配置模型。回到导入窗口，选择「大模型识别」，粘贴大纲原文后点击「导入」。'
            '导入完成后，在知识体系中核对科目、章节和考纲要求。',
        example: _modelExample,
      ),
    ],
  );
}

class _GuideSection extends StatelessWidget {
  const _GuideSection({
    required this.title,
    required this.instructions,
    required this.example,
  });

  final String title, instructions, example;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(instructions),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: SelectableText(example),
          ),
          TextButton.icon(
            icon: const Icon(Icons.copy_outlined),
            label: const Text('复制示例'),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: example));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context)
                  .showSnackBar(const SnackBar(content: Text('已复制示例')));
            },
          ),
        ],
      ),
    );
  }
}
