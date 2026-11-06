# 简体中文翻译审校

本轮审校了设置和快捷键两个 String Catalog：Settings 134 个键，Shortcuts 196 个键。未提交目录修订；先前按孤立键名推断的三项修订已撤回，需结合调用点确认上下文后再审校。

`Survey` 指同时排列所选多张照片以便筛选比较的视图，统一建议译为“多图对比”。`Library` 按语境分别译为“图库”（管理模块）和“照片库”（照片集合或存储库）。

本轮另交付 Shell 68 条、Palette 106 条，以及 Develop 200 条（按当时稳定的字母序区间，末键为 `Green Primary`）。Develop 输入持续由工程工作流扩充；后续按翻译键集合差异补齐。SF Symbols 键不是面向用户的文案，应由提取流程排除。

第二批 Develop 固定输入 200 条已输出到 `develop-translations-2.json`。复核了 BorderLayout 中 `A Paper` 的含义，已修正为“A 系列纸张”。5 条被截断的英文片段标记为 `needsRewrite`，3 个代码/配置标识标记为 `doNotTranslate`。占位符数量和内容已逐条校验。

第三批固定 Develop 输入 200 条已输出到 `develop-translations-3.json`。`SELECT id, parent, path FROM folders` 是 SQL 查询而非界面文案，标记为 `doNotTranslate`。复核了边框形状、景观蒙版类别和 `A Paper` 的枚举上下文；品牌/格式名按名称保留。

设计参数最终批次包含 174 条，输出到 `develop-design-final-translations.json`。5 条被拆开的 Sky 模型说明和 Apple Photos 说明片段标记为 `needsRewrite`；其余条目保留原占位符。根据 Trash 帮助文本的拼接上下文，调整了“放回”短语跨两个本地化条目时的译文，使拼接后语义连贯。


第五批固定输入 200 条（Develop 44、Design 23、LibraryUI 133）已输出到 `translations-batch-5.json`。11 条不完整或从完整文案拆出的片段标记为 `needsRewrite`。检查了文件记录时区菜单、“审核”导入结果、Apple 照片权限文案及导入摘要上下文，并按实际调用语境选择译法。

第六批固定输入共 200 条，包含 Export 100 条及 LibraryUI 100 条，已输出到 `translations-batch-6.json`。所有条目的占位符序列均通过校验。检查了 Lightroom 导入状态、Apple 照片权限与导入摘要、智能收藏集规则文本和导出文件冲突提示；本批未发现需标记重写的源片段。

第七批固定输入共 196 条，包含 Develop 16 条及 LibraryUI 180 条，已输出到 `translations-batch-7.json`。所有占位符序列均已校验。按调用点确认了中断导入和回滚状态、嵌套收藏集的“顶层”、图库侧栏目标收藏集、Apple 照片保留状态，以及照片库与图库模块的术语区分；拆分的连接短语按其拼接语境翻译，本批未发现需要重写的源文案。

第八批固定输入共 200 条，包含 Export 9 条及 LibraryUI 191 条，已输出到 `translations-batch-8.json`。所有占位符序列均已校验。复核了导出失败原因、命名模板字段、移动/回滚状态和照片库位置描述；专名 Aperture 保留原名，本批未发现需重写的源文案。

第九批固定输入 200 条（LibraryUI 199、Export 1）已输出到 `translations-batch-9.json`。所有占位符序列均已校验；按上下文将 Survey 统一为“多图对比”，将未导入的 Lightroom 内容标题译为“未导入”。未发现需重写的源文案。

第十批固定输入共 200 条，包含 LibraryUI 75 条及 Auxiliary 125 条，已输出到 `translations-batch-10.json`。占位符序列和命名模板语法示例均已核对。保留 SAM 3、Adobe、Fujifilm、redlamp.app 等专名；Color Chrome 按相机功能名称保留原文。

第十一批固定输入共 200 条 Auxiliary 文案已输出到 `translations-batch-11.json`，占位符序列已校验。保留 GitHub、Fujifilm、raw.pixls.us、SAM 3、PhotoKit、redlamp.app 等专名；未发现需重写的源文案。

第十二批固定输入 200 条 Auxiliary 文案已输出到 `translations-batch-12.json`，占位符序列已核验。`CameraBenchReport.swift` 的英文键 `Redlamp's has artefacts` 有语法错误，译文按“Redlamp 的渲染存在伪影”处理；建议源文案改为 “Redlamp's rendering has artefacts”。

第十三批固定输入共 200 条，包含 Auxiliary 198 条及 Develop 2 条，已输出到 `translations-batch-13.json`。占位符按英文目录模板核验；recipe.issue.* 为稳定键名，对应值已翻译且参数占位符保留。许可证标识、参数 ID、文件名、格式标记和远端错误内容未作翻译。

第十四批固定输入共 200 条（Auxiliary 13、BuiltIns 187）已输出到 `translations-batch-14.json`，占位符均已核验。保留实际胶片型号和厂商名称；按摄影语境将 print film/相纸区分为电影拷贝胶片或相纸。“Chrome”保留原文，因为它是相机配方使用的内置外观槽名称。

第十五批冻结输入 169 条 BuiltIns 文案已输出到 `translations-batch-15.json`，占位符均已核验。产品胶片型号保留原文；应用自有名称与说明已翻译，摄影语境中的相纸、拷贝胶片和暗房冲印术语按含义区分。“Reproduction”译为“翻拍”。

第十七批固定输入共 84 条 LibraryUI 文案已输出到 `translations-batch-17.json`。占位符序列均已核验；按来源上下文处理了文件、RAW/JPEG 配对、照片库健康检查和回滚状态。

第十八批固定输入共 200 条已输出到 `translations-batch-18.json`，占位符已按实际英文目录值核验。区分 Develop 的 treatment.color“彩色”、滤镜/蒙版的 Color“颜色”、Develop 风景蒙版“风景”与 Library 筛选方向“横向”。其余摄影参数和镜头字段按上下文翻译。

第十九批固定输入 24 条已输出到 `translations-batch-19.json`，涵盖 2 条 Develop 和 22 条 Shell 菜单/快捷键文案。保留 Spotlight 和 Mission Control 的系统专名。

第二十一批固定输入 200 条已输出到 `translations-batch-21.json`。查询筛选语法中的 `rating`, `iso`, `focal`, `raw`, `jpeg`, `pick` 等标记保持原文；相机厂商和型号名保留。镜头方位/图库方向词与蒙版类别分别按上下文处理。
