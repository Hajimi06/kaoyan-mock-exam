# 研习 · 现代极简学习工作台

版本：0.2，2026-11-14。当前设计与实现入口。业务规则仍以 CLAUDE.md 为准；本目录维护视觉、组件和布局规范。

## 当前方向

默认冷白内容背景、深海军蓝固定导航、靛蓝操作、薄荷绿进度；保留配套深色主题。减少宣传性标题，优先呈现资料、试卷与练习内容。实际界面只使用已经实现的功能与真实数据；先前静态原型不是产品功能清单。

- [Design tokens](tokens.md)
- [组件规范](components.md)
- [页面交互规范](patterns.md)
- [本轮实施计划与验证](workspace-upgrade-plan.md)
- [竞品调研及纠偏依据](research/2026-11-14/report.md)

## 已有功能的呈现

| 区域 | 实际能力 |
|---|---|
| 学习概览 | 当前配置、知识点数、真题数、模拟试卷、模块真题分布、最近试卷；知识点作答统计注明统计口径 |
| 配置管理 | 创建、切换、复制、重命名、删除配置 |
| 知识体系 | 粘贴大纲文本生成知识树；模块/章节/知识点展示和既有编辑；导入参考资料文本 |
| 真题库 | 手动录入、JSON 导入、导入核对、配图、查看详情、删除 |
| 生成模拟卷 | 知识点范围、权重、固定合并组、平行卷与去重；分布预览直接调用现有 planner |
| 我的试卷 | 试卷列表、实际题量、生成题库与完整详情 |
| 逐题练习 | 单选逐题提交、保存 Attempt、判分、解析和本轮结果；右侧显示本轮实际已提交/答对/待答数量 |
| 学习复盘 | 当前配置的错题回顾、知识点正确率与作答次数 |
| 全局设置 | endpoint、API Key、model，供所有配置使用 |

未加入每日目标、学习打卡、收藏、定时考试、任意跳题、上一题回看、断点续答、趋势图或后台任务。多选、填空和解答的数据可录入、可查看，不据此声称练习页支持这些题型自动判分。PDF/Word 完整文件导入、原卷跳转等规划功能也不因视觉升级而自动成为可用能力。

## 响应式布局

- 窗口宽 ≥1000：186px 固定海军蓝导航；720–999：64px 图标导航；更窄时使用抽屉。
- 内容宽 ≥820 且存在辅助信息：中央内容加 190px 侧栏；不足时辅助信息追加在正文下方。
- 概览侧栏显示真实资料与已归类作答统计，组卷侧栏显示实际计划，练习侧栏显示本轮提交进度。其他页面不为了凑三栏添加无关内容。
- 常规工作区最大 1200；长题阅读区域约 720，单独限制行长。
- 导航只指向现有页面。配置切换后重建业务导航栈，防止新配置与旧范围混用；系统返回优先处理内部页面；返回概览刷新统计。一级导航无转场等待，避免重复刷新。

## 实现入口

- `lib/src/design_system/tokens.dart`、`theme.dart`：配色、字体、空间、Material 控件主题。
- `components.dart`：按钮、提示、分区、答案选项。
- `layout.dart`：统一页面、页壳、辅助栏、内容面板、标题、任务卡、表单、状态、统计、弹窗。
- `question_components.dart`：题目卡片、详情阅读与各题型参考答案展示。
- `lib/src/ui/workspace_screen.dart`：真实导航工作台及响应式侧栏。
- `workspace_navigation.dart`、`workspace_data.dart`：现有页面映射和概览数据读取。
- `main.dart`：进入 WorkspaceScreen。

字体已作为资源打包，应用无需联网加载。Inter、Noto Sans SC 来自 [Google Fonts Inter](https://github.com/google/fonts/tree/main/ofl/inter) 和 [Google Fonts Noto Sans SC](https://github.com/google/fonts/tree/main/ofl/notosanssc)，随附 OFL 许可文件位于 assets/fonts/。

## 检查与预览

运行 `flutter analyze --no-pub` 和 `flutter test --no-pub`。测试覆盖已有业务、导航、配置切换、系统返回、统计刷新、320/390/1280 布局、大字号、浅深主题及短屏弹窗。

预览由真实 Flutter 组件和固定测试数据渲染，不是用户的资料：
[工作台](previews/workspace-desktop.png) · [工作台内组卷](previews/workspace-generate-desktop.png) · [工作台内作答](previews/workspace-practice-desktop.png)。

截图生成：`flutter test --no-pub test/design_system/screens_test.dart --dart-define=CAPTURE_DESIGN=true`。截图使用已打包的字体。

Windows 实际窗口已检查，发布版启动用于性能体验。侧栏移除了会触发上游 Windows 无障碍树问题的冗余 Tooltip，并保留明确的读屏标签。

