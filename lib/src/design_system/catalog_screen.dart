import 'package:flutter/material.dart';

import 'design_system.dart';

class DesignSystemCatalog extends StatelessWidget {
  const DesignSystemCatalog({super.key});
  @override
  Widget build(BuildContext context) => StudyPage(
    title: '设计系统 · 组件目录',
    children: [
      const StudyHeader(
        eyebrow: '组件 · 布局与内容',
        title: '研习设计系统',
        description: '页面容器、任务卡、内容面板与状态反馈，用同一套规则承载准备、练习和复盘。',
      ),
      StudyActionCard(
        icon: Icons.account_tree_outlined,
        title: '知识体系',
        description: '任务卡支持长名称、说明与操作入口。',
        onTap: () {},
      ),
      const StudySection(
        title: '统计记录',
        child: AccuracyRow(name: '树与二叉树', correct: 4, total: 10),
      ),
      const StudySection(
        title: '空状态',
        child: StudyStateView(
          title: '还没有作答记录',
          description: '完成练习后，在这里查看学习记录。',
        ),
      ),
      StudySection(
        title: '操作',
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            StudyButton(label: '生成模拟卷', onPressed: () {}),
            const StudyButton(label: '生成中…', busy: true),
            const StudyButton(label: '请先选择知识点'),
          ],
        ),
      ),
      StudySection(
        title: '输入',
        child: StudyField(
          decoration: const InputDecoration(
            labelText: '配置名称',
            helperText: '例如：408 第二轮复习',
          ),
        ),
      ),
      const StudySection(
        title: '状态反馈',
        child: Column(
          children: [
            StudyNotice(text: 'AI 生成内容，请结合参考资料核对。'),
            SizedBox(height: 12),
            StudyNotice(text: '已生成 37/40 题，未形成完整模拟卷。', tone: StudyTone.warning),
          ],
        ),
      ),
      StudySection(
        title: '答案状态',
        child: Column(
          children: [
            AnswerOption(
              letter: 'A',
              text: '未提交的选项',
              selected: false,
              onSelect: () {},
            ),
            AnswerOption(
              letter: 'B',
              text: '已选择，尚未提交',
              selected: true,
              onSelect: () {},
            ),
            const AnswerOption(
              letter: 'C',
              text: '这是正确答案',
              selected: false,
              result: AnswerResult.correct,
            ),
            const AnswerOption(
              letter: 'D',
              text: '保留用户提交的错误答案，长文本自然换行，便于查看和复盘。',
              selected: true,
              result: AnswerResult.wrong,
            ),
          ],
        ),
      ),
    ],
  );
}
