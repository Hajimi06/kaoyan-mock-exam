# Design tokens

尺寸采用 Flutter 逻辑像素。页面使用语义主题，品牌原色与可读性增强后的操作色分开维护。

## 配色

用户指定品牌原色：海军蓝 #17243B、靛蓝 #6579DF、冷白 #F5F7FB、薄荷绿 #65C5AC、暖琥珀 #EAB275。品牌原色保留在 StudyPalette；普通字号操作与链接使用靛蓝深阶 #5266C7，保障白底文字和按钮文字对比度。

| Token | 浅色 | 深色 | 用途 |
|---|---|---|---|
| color.navigation | #17243B | #17243B | 全局侧栏 |
| color.canvas | #F5F7FB | #111C30 | 页面背景 |
| color.surface | #FFFFFF | #1B263B | 阅读面、卡片 |
| color.surfaceMuted | #EEF1F7 | #2A3650 | 分组、进度轨道 |
| color.text | #26334B | #E6EBF6 | 正文 |
| color.textSecondary | #66758D | #B0BDD2 | 辅助信息 |
| color.brandIndigo | #6579DF | #6579DF | 品牌原色 |
| color.primary | #5266C7 | #AEBBFF | 主操作、链接、焦点 |
| color.onPrimary | #FFFFFF | #1D2B60 | 主按钮内容 |
| color.selectedSurface | #EEF1FC | #2D3656 | 选中底色 |
| color.border | #E7EBF3 | #3B4962 | 轻描边 |
| color.controlBorder | #7E8AA2 | #8795AF | 输入控件 |
| color.progress | #65C5AC | #65C5AC | 完成进度 |
| color.success | #26735D | #86DDB3 | 正确反馈文字 |
| color.successSurface | #EAF6F1 | #183A2B | 正确背景 |
| color.warning | #855B29 | #FFD18A | 待核对提示文字 |
| color.warningSurface | #FBF2E6 | #43331A | 暖琥珀浅底 |
| color.danger | #B42332 | #FFADB5 | 错误、删除 |
| color.dangerSurface | #FFF0F1 | #48252D | 错误背景 |

来源标签不代表质量结论。未提交选项仅表达选择，提交后才显示正误。进度色不替代完成数量，正确反馈同时使用文字。

已计算的浅色组合：操作色/白底 5.14:1、辅助文字/白底 4.67:1、正文/白底 12.67:1、操作色/选中浅底 4.56:1。该结果不等于全界面所有状态都完成了无障碍验收。

## 字体与排版

Inter + Noto Sans SC（思源黑体同源字形），系统回退为苹方、微软雅黑。两套字体与 OFL 许可均位于 assets/fonts/，通过 pubspec.yaml 登记并随应用离线使用。此次以最新视觉规范替代此前宋体与 Times New Roman 方案。

| 角色 | 字号 / 行高倍数 | 字重 |
|---|---|---|
| 页面标题 | 20 / 1.6 | 600 |
| 分区标题 | 16 / 1.8 | 600 |
| 题目正文 | 15 / 1.95 | 400 |
| 正文与选项 | 14 / 1.9 | 400 |
| 按钮标签 | 13 / 1.6 | 500 |
| 辅助信息 | 11–12 | 400 |

正文左对齐，题干和解析完整换行；系统字号增大时自然增长，不用缩字解决溢出。

## 布局与形状

- 间距：4、8、12、16、20、24、32。
- 左导航：186；中等窗口折为 64；<720 改抽屉。
- 辅助栏：190；内容可用宽不足 820 时移到正文后。
- 工作区最大 1200；题目阅读宽度约 720。
- 控件圆角 8、卡片 12，小标签可用胶囊形。
- 卡片浅灰描边，默认无明显阴影。
- 主按钮命中区至少 48；次要按钮至少 44。

颜色由 ColorScheme、StudyPalette 与 StudyColors ThemeExtension 提供；字号由 TextTheme 提供；按钮、输入、卡片由 ComponentTheme 统一设置。禁止在业务页复制一套新的主题。
