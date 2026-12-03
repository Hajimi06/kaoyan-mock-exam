# 组件库规格

这是完整组件契约。已实现基础操作、布局、内容和题目组件，实际 API 见 lib/src/design_system 下的 components.dart、layout.dart 和 question_components.dart；表内未在代码中暴露的变体与扩展能力仍为设计目标。基础层优先封装 Material 控件，保留键盘、焦点、语义与点击反馈；禁止为了外观用不可访问的手势容器替代按钮。

## 基础组件

| 组件 | 输入 / 变体 | 行为与状态 |
|---|---|---|
| StudyButton | label、icon、onPressed；primary/secondary/text/danger；busy | 同一任务区一个 primary；busy 保留按钮宽度，显示动作文字和进度，阻止重复提交 |
| StudyField | label、value、helper、error、onChanged；text/number/secret/multiline | 常驻标签；错误在字段下；密钥默认隐藏；输入不合法保留原值，不静默截断 |
| StudySection | title、description、child、action | 标题与内容间 12，区域间 24；避免卡片套卡片 |
| StudyStatus | label、tone、icon | neutral/info/success/warning/danger；文字和图标同时表达，不可只给色点 |
| StudyStateView | loading/empty/error；title、description、action | loading 不冒充空；empty 给下一步；error 保留已有内容，允许适用的重试 |
| StudyNotice | tone、title、body、action | 持续影响当前任务的信息放页内；保存成功才用短暂提示 |
| StudyConfirmDialog | title、impact、confirmLabel、onConfirm | 删除写出对象和连带影响；取消为安全默认焦点；不能用模糊「确定」 |
| StudyPage | title、contextLabel、body、bottomAction | SafeArea、统一最大宽度、可滚动；键盘弹起不遮住提交区 |

共同状态：default、hover、pressed、focused、disabled；可提交组件另有 busy。焦点环始终可见，icon-only 动作必须有 tooltip 与可读标签。

## 领域组件

| 组件 | 内容契约 | 规则 |
|---|---|---|
| ExamContextHeader | 配置名称、选中状态、切换回调 | 长名换行；无配置提供创建入口；不混入全局 API 设置 |
| KnowledgeTreeRow | 层级、名称、展开、checked/partial/unchecked、权重 | 模块→章节→知识点，每层缩进 16；展开与勾选分开命中；聚合选择显示半选；权重说明影响范围 |
| QuestionCard | 题干摘要、题型、来源、知识点名称、详情回调 | 不向用户显示知识点数据库 ID；答案仅在详情/复盘授权场景展示 |
| QuestionContent | 题干、图片、代码/公式内容、阅读模式 | 长内容可滚动，图片保持比例并支持查看；资源缺失显示占位说明；公式渲染器未接入时明确展示原文 |
| AnswerOption | 标号、内容、selected、result、onSelect | 整行最小 48；文字换行。结果枚举 none/correct/wrong/neutral，已选与正误分离 |
| AnswerExplanation | 用户答案、正确答案、解析 | 只在提交成功后显示；正确答案用文字指明；用户答错时保留原选项，不自动改选 |
| PaperCard | 标题、配置名、实际题数、时间、状态、开始回调 | generating/ready/partial/failed；实际题数与计划不符不可显示完整就绪 |
| DistributionSummary | 模块名称、计划数、实际数、总数、策略说明 | 408 示例 11/11/10/8，组件接受任意模块；固定结构下明确总量不可编辑原因 |
| GenerationStatus | 阶段文本、可选真实完成数/总数、错误、可用操作 | 当前服务只支持不定进度；有真实计数后才显示确定进度；无取消/恢复能力时不提供相应按钮 |
| ImportReview | 待导入数量、重复数、问题项、确认回调 | 预览后入库；失败显示具体项；不能将残缺题作为可练习题 |
| AccuracyRow | 知识点名称、正确次数、总作答次数 | 显示「6/10 次 · 60%」；总数为 0 显示暂无记录，不能显示 0% |

AnswerOption 状态优先级：已提交结果 > 已选 > 默认；提交中锁定操作，但保留选择视觉。提交失败回到可提交状态，保留原答案。正确、错误标签分别带勾和叉及文字。业务层负责存储和去重，组件不得自行判定数据库写入成功。

## 组件目录验收案例

实现时提供开发用组件目录页，展示浅深色、长中文、两倍字号、键盘焦点、无数据、失败与忙碌状态。至少覆盖：四个不同长度选项；长题干加图片；错误答案与正确答案并存；三层知识点半选；超长配置名；0 次与 1 次答题统计；不足 40 题的生成结果。目录页使用固定样例，不调用 API，不修改真实题库。



## 工作台升级实现补充

StudyPage 与 StudyScaffold 由 layout.dart 统一提供。StudyPage 接受可选 aside 和 maxWidth：宽屏并列辅助栏，窄屏追加在内容下方。StudyChrome 只传递抽屉入口，不承载业务导航。

StudyMetric 和 StudySummaryLine 展示真实数据；StudyPanel 在有界内容区铺满宽度。导航由 UI 层 WorkspaceScreen 管理，不把数据库或路由映射放进通用组件。

Windows 侧栏使用显式 Semantics 标签和点击动作，避免在滚动导航内重复包裹 Tooltip；未全局禁用无障碍。该兼容性调整对应 [Flutter 官方问题记录](https://github.com/flutter/flutter/issues/182444)，仍需持续关注上游修复。
