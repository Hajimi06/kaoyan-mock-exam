# 设计系统实施计划

目标：落实 docs/design-system 的主题、可复用组件与示例目录，并迁移首页和练习页。
架构：tokens.dart 提供尺寸与语义颜色，theme.dart 构建浅深 Material 主题，components.dart 提供纯展示组件，catalog_screen.dart 展示固定样例。业务数据继续由页面管理。

- [x] 新建组件测试：忙碌按钮不能触发回调，答案选中与提交结果分离，320 宽两倍字号可滚动。
- [x] 运行 flutter test test/design_system，确认缺少设计系统导致失败。
- [x] 实现 tokens、theme、components 和统一导出；使用 Material 控件保留交互语义。
- [x] 建立示例目录，迁移 main.dart、home_screen.dart 和 practice_screen.dart。
- [x] 运行 dart format、flutter analyze 和 flutter test，修复本次变更的问题。
- [x] 审查差异并更新设计系统文档的实现状态和使用入口。

验证记录：43 项测试通过。代码审查修正了提交期间重复操作、深色正文前景色与切题滚动位置。测试包含已有 drift 多数据库实例警告，未导致失败。

